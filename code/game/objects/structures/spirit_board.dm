/obj/structure/spirit_board
	name = "spirit board"
	gender = FEMALE
	desc = "Деревянная доска с вырезанными буквами для спиритических сеансов."
	icon = 'icons/obj/objects.dmi'
	icon_state = "spirit_board"
	density = TRUE
	anchored = TRUE
	var/used = FALSE
	var/cooldown = 0
	var/planchette = "А"
	var/lastuser = null

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/structure/spirit_board/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/structure/spirit_board/get_ru_names()
	return alist(
		NOMINATIVE = "спиритическая доска",
		GENITIVE = "спиритической доски",
		DATIVE = "спиритической доске",
		ACCUSATIVE = "спиритическую доску",
		INSTRUMENTAL = "спиритической доской",
		PREPOSITIONAL = "спиритической доске",
	)

/obj/structure/spirit_board/examine(mob/user)
	. = ..()
	. += span_notice("Указатель остановился на букве \"[planchette]\".")

/obj/structure/spirit_board/attack_hand(mob/user as mob)
	if(..())
		return
	spirit_board_pick_letter(user)

/obj/structure/spirit_board/attack_ghost(mob/dead/observer/user as mob)
	spirit_board_pick_letter(user)

/obj/structure/spirit_board/proc/spirit_board_pick_letter(mob/M)
	if(!spirit_board_checks(M))
		return 0

	if(!used)
		used = TRUE
		notify_ghosts("Кто-то начинает спиритический сеанс: [get_area(src)]!", source = src)

	planchette = tgui_input_list(usr, "Выберите букву.", "Спиритический сеанс!", list("А", "Б", "В", "Г", "Д", "Е", "Ё", "Ж", "З", "И", "Й", "К", "Л", "М", "Н", "О", "П", "Р", "С", "Т", "У", "Ф", "Х", "Ц", "Ч", "Ш", "Щ", "Ъ", "Ы", "Ь", "Э", "Ю", "Я"))
	add_attack_logs(M, src, "Picked a letter on [src] which was \"[planchette]\".")
	cooldown = world.time
	lastuser = M.ckey

	var/turf/T = loc
	sleep(rand(20,30))
	if(T == loc)
		visible_message(span_notice("Указатель медленно движется... и останавливается на букве \"[planchette]\"."))

/obj/structure/spirit_board/proc/spirit_board_checks(mob/M)
	//cooldown
	var/bonus = 0
	if(M.ckey == lastuser)
		bonus = 10 //Give some other people a chance, hog.

	if(cooldown > world.time - (30 + bonus))
		return 0 //No feedback here, hiding the cooldown a little makes it harder to tell who's really picking letters.

	//lighting check
	var/light_amount = 0
	var/turf/T = get_turf(src)
	if(T)
		light_amount = T.get_lumcount(0.5) * 10
	else
		light_amount = 10

	if(light_amount > 2)
		to_chat(M, span_warning("Здесь слишком светло для спиритического сеанса!"))
		return 0

	//mobs in range check
	var/users_in_range = 0
	for(var/mob/living/L in orange(1,src))
		if(L.ckey && L.client)
			if((world.time - L.client.inactivity) < (world.time - 300) || L.incapacitated || HAS_TRAIT(L, TRAIT_HANDS_BLOCKED))//no playing with braindeads or corpses or handcuffed dudes.
				to_chat(M, span_warning("Похоже, [L.declent_ru(NOMINATIVE)] не обраща[PLUR_ET_YUT(L)] внимания..."))
			else
				users_in_range++

	if(users_in_range < 2)
		to_chat(M, span_warning("Для спиритического сеанса недостаточно людей!"))
		return 0

	return 1
