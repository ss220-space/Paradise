#define BIBLE_COOLDOWN 1 MINUTES
#define BOOK_COOLDOWN 6 SECONDS
/*
 * Library Computer
 */
/obj/machinery/computer/library/checkout
	name = "Library Computer"
	var/arcanecheckout = 0
	//var/screenstate = 0 // 0 - Main Menu, 1 - Inventory, 2 - Checked Out, 3 - Check Out a Book
	var/buffer_book
	var/buffer_mob
	var/upload_category = "Fiction"
	var/list/checkouts = list()
	var/list/inventory = list()
	var/checkoutperiod = 5 // In minutes
	var/obj/machinery/libraryscanner/scanner // Book scanner that will be used when uploading books to the Archive

	COOLDOWN_DECLARE(bibledelay)
	var/booklist

/obj/machinery/computer/library/checkout/get_ru_names()
	return alist(
		NOMINATIVE = "библиотечный компьютер",
		GENITIVE = "библиотечного компьютера",
		DATIVE = "библиотечному компьютеру",
		ACCUSATIVE = "библиотечный компьютер",
		INSTRUMENTAL = "библиотечным компьютером",
		PREPOSITIONAL = "библиотечном компьютере",
	)

/obj/machinery/computer/library/checkout/attack_hand(mob/user)
	if(..())
		return
	interact(user)

/obj/machinery/computer/library/checkout/interact(mob/user)
	if(interact_check(user))
		return

	var/dat = "<div class='library-console'>"
	if(screenstate != 0 && screenstate != 8)
		dat += "<div class='library-nav'><a href='byond://?src=[UID()];switchscreen=0'>Назад в главное меню</a></div>"
	switch(screenstate)
		if(0)
			// Main Menu

			dat += {"<div class='library-group'>
				<h3>Фонд и выдача</h3>
				<div class='library-actions'>
					<a href='byond://?src=[UID()];switchscreen=1'>Библиотечный фонд</a>
					<a href='byond://?src=[UID()];switchscreen=2'>Выданные книги</a>
					<a href='byond://?src=[UID()];switchscreen=3'>Выдать книгу</a>
				</div>
			</div>
			<div class='library-group'>
				<h3>Архив</h3>
				<div class='library-actions'>
					<a href='byond://?src=[UID()];switchscreen=4'>Поиск в архиве</a>
					<a href='byond://?src=[UID()];switchscreen=5'>Загрузить книгу</a>
				</div>
			</div>
			<div class='library-group'>
				<h3>Печать</h3>
				<div class='library-actions'>
					<a href='byond://?src=[UID()];switchscreen=6'>Напечатать библию</a>
					<a href='byond://?src=[UID()];switchscreen=7'>Руководства</a>
				</div>
			</div>"}
			if(obj_flags & EMAGGED)
				dat += "<div class='library-group library-restricted'><h3>Ограниченный доступ</h3><div class='library-actions'><a href='byond://?src=[UID()];switchscreen=8'>Архив запретных знаний</a></div></div>"

			if(src.arcanecheckout)
				new /obj/item/melee/cultblade/dagger(src.loc)
				to_chat(user, span_warning("Вы с трудом сохраняете рассудок после нескольких секунд просмотра архива. Единственное напоминание об этом — странный кинжал, лежащий на столе. Вы не помните, откуда он взялся."))
				user.visible_message("[user] несколько мгновений смотр[PLUR_IT_YAT(user)] на пустой экран с застывшим от ужаса лицом. Когда оцепенение проходит, кажется, будто на лице прибавилось несколько лет.", 2)
				src.arcanecheckout = 0
		if(1)
			// Inventory
			dat += "<h3>Библиотечный фонд</h3><div class='library-list'>"
			for(var/obj/item/book/b in inventory)
				dat += "<div class='library-entry'><div class='library-row-title'>[b.library_display_name()]</div><div class='library-actions'><a class='library-secondary' href='byond://?src=[UID()];delbook=[b.UID()]'>Удалить</a></div></div>"
			dat += "</div>"
		if(2)
			// Checked Out
			dat += "<h3>Выданные книги</h3><div class='library-list'>"
			for(var/datum/borrowbook/b in checkouts)
				var/timetaken = world.time - b.getdate
				//timetaken *= 10
				timetaken /= 600
				timetaken = round(timetaken)
				var/timedue = b.duedate - world.time
				//timedue *= 10
				timedue /= 600
				if(timedue <= 0)
					timedue = "<span style='color: red;'><b>(ПРОСРОЧЕНО)</b> [timedue]</span>"
				else
					timedue = round(timedue)

				dat += {"<div class='library-entry'>
					<div class='library-row-title'>[b.bookname]</div>
					<div>Читатель: [b.mobname]</div>
					<div class='library-muted'>Выдано (мин. назад): [timetaken] &middot; Осталось (мин.): [timedue]</div>
					<div class='library-actions'><a href='byond://?src=[UID()];checkin=[b.UID()]'>Принять книгу</a></div>
				</div>"}
			dat += "</div>"
		if(3)
			// Check Out a Book

			dat += {"<h3>Выдать книгу</h3>
				<div class='library-group'>
					<table class='library-fields'>
						<tr><td>Книга</td><td>[src.buffer_book]</td><td><a href='byond://?src=[UID()];editbook=1'>Изменить</a></td></tr>
						<tr><td>Читатель</td><td>[src.buffer_mob]</td><td><a href='byond://?src=[UID()];editmob=1'>Изменить</a></td></tr>
						<tr><td>Дата выдачи</td><td>[world.time/600]</td><td></td></tr>
						<tr><td>Срок возврата</td><td>[(world.time + checkoutperiod)/600]</td><td></td></tr>
						<tr><td>Срок выдачи (мин.)</td><td>[checkoutperiod]</td><td><a href='byond://?src=[UID()];increasetime=1'>+</a> <a href='byond://?src=[UID()];decreasetime=1'>-</a></td></tr>
					</table>
					<div class='library-actions'><a class='library-primary' href='byond://?src=[UID()];checkout=1'>Подтвердить выдачу</a></div>
				</div>"}
		if(4)
			dat += "<h3>Внешний архив</h3>"
			if(!SSdbcore.IsConnected())
				dat += "<div class='library-error'><b>ОШИБКА</b>: не удалось подключиться к внешнему архиву. Обратитесь к системному администратору.</div>"
			else
				num_results = src.get_num_results()
				num_pages = ceil(num_results/LIBRARY_BOOKS_PER_PAGE)
				var/pagelist = get_pagelist()
				dat += {"<div class='library-group'>
					<h3>Настройки поиска</h3>
					<table class='library-fields'>
						<tr><td>Название</td><td><a href='byond://?src=[UID()];settitle=1'>[query.title || "Любое"]</a></td></tr>
						<tr><td>Категория</td><td><a href='byond://?src=[UID()];setcategory=1'>[category_label(query.category)]</a></td></tr>
						<tr><td>Автор</td><td><a href='byond://?src=[UID()];setauthor=1'>[query.author || "Любой"]</a></td></tr>
					</table>
					<div class='library-actions'>
						<a class='library-primary' href='byond://?src=[UID()];search=1'>Начать поиск</a>
						<a href='byond://?src=[UID()];id=-1'>Заказать по SS<sup>13</sup>BN</a>
					</div>
				</div>"}
				dat += pagelist

				dat += {"<form class='library-page-form' name='pagenum' action='?src=[UID()]' method='get'>
										<input type='hidden' name='src' value='[UID()]'>
										<input type='text' name='pagenum' value='[page_num]' maxlength="5" size="5">
										<input type='submit' value='Перейти на страницу'>
							</form>"}

				dat += {"<table class='library-results'>
					<tr>
						<th>Автор</th>
						<th>Название</th>
						<th>Категория</th>
						<th>Действия</th>
					</tr>"}

				for(var/datum/cachedbook/CB in get_page(page_num))
					var/author = CB.author
					var/controls =  "<a href='byond://?src=[UID()];id=[CB.id]'>\[Заказать\]</a>"
					controls += {" <a href="byond://?src=[UID()];flag=[CB.id]">\[[CB.flagged ? "Отмечено" : "Пожаловаться"]\]</a>"}
					if(check_rights(R_ADMIN, FALSE, user = user))
						controls +=  " <a style='color:red' href='byond://?src=[UID()];[HrefToken()];del=[CB.id]'>\[Удалить\]</a>"
						author += " (<a style='color:red' href='byond://?src=[UID()];[HrefToken()];delbyckey=[ckey(CB.ckey)]'>[ckey(CB.ckey)])</a>)"
					dat += {"<tr>
						<td>[author]</td>
						<td>[CB.title]</td>
						<td>[category_label(CB.category)]</td>
						<td class='library-result-actions'>[controls]</td>
					</tr>"}

				dat += "</table><br />[pagelist]"

		if(5)
			dat += "<h3>Загрузить новую книгу</h3>"
			if(!scanner)
				for(var/obj/machinery/libraryscanner/S in range(9))
					scanner = S
					break
			if(!scanner)
				dat += "<div class='library-error'>Сканер не найден в зоне действия беспроводной сети.</div>"
			else if(!scanner.cache)
				dat += "<div class='library-error'>В памяти сканера нет данных.</div>"
			else

				dat += {"<div class='library-group'><div class='library-muted'>Данные готовы к загрузке</div>
					<table class='library-fields'><tr><td>Название</td><td>[scanner.cache.name]</td></tr>"}
				if(!scanner.cache.author)
					scanner.cache.author = "Anonymous"

				dat += {"<tr><td>Автор</td><td><a href='byond://?src=[UID()];uploadauthor=1'>[scanner.cache.author]</a></td></tr>
					<tr><td>Категория</td><td><a href='byond://?src=[UID()];uploadcategory=1'>[category_label(upload_category)]</a></td></tr></table>
					<div class='library-actions'><a class='library-primary' href='byond://?src=[UID()];upload=1'>Загрузить</a></div></div>"}
		if(7)
			dat += "<h3>Напечатать руководство</h3>"
			dat += "<div class='library-manuals'>"

			var/list/forbidden = list(
				/obj/item/book/manual/random
			)

			if(!(obj_flags & EMAGGED))
				forbidden |= /obj/item/book/manual/nuclear

			var/manualcount = 1
			var/obj/item/book/manual/M = null

			for(var/manual_type in subtypesof(/obj/item/book/manual))
				if(!(manual_type in forbidden))
					M = new manual_type()
					dat += "<a class='library-manual' href='byond://?src=[UID()];manual=[manualcount]'>[M.title]</a>"
					QDEL_NULL(M)
				manualcount++
			dat += "</div>"

		if(8)

			dat += {"<h3>Доступ к архиву запретных знаний, версия 1.3</h3>
				Вы точно хотите продолжить? Компания \"Элдрич Артефактс\" не несёт ответственности за утрату рассудка в результате ваших действий.<p>
				<a href='byond://?src=[UID()];arccheckout=1'>Да.</a><br>
				<a href='byond://?src=[UID()];switchscreen=0'>Нет.</a><br>"}

	dat += "</div>"
	var/datum/browser/B = new /datum/browser(user, "library", "Управление библиотекой")
	B.set_content(dat)
	B.add_stylesheet("dark_inputs", "html/dark_inputs.css")
	B.add_stylesheet("library_console", "html/css/library.css")
	B.open()

/obj/machinery/computer/library/checkout/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		to_chat(user, span_notice("Вы обходите ограничения печати компьютера."))
		balloon_alert(user, "взломано")
	return TRUE

/obj/machinery/computer/library/checkout/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/barcodescanner))
		add_fingerprint(user)
		var/obj/item/barcodescanner/scanner = I
		scanner.computer = src
		atom_say("Сканер был успешно привязан.", FALSE)
		playsound(src, 'sound/machines/ping.ogg', 20)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/computer/library/checkout/wrench_act(mob/living/user, obj/item/I)
	return default_unfasten_wrench(user, I)

/obj/machinery/computer/library/checkout/Topic(href, href_list)
	if(..())
		close_window(usr, "library")
		onclose(usr, "library")
		return 1

	if(href_list["pagenum"])
		if(!num_pages)
			page_num = 1
		else
			var/pn = text2num(href_list["pagenum"])
			if(!isnull(pn))
				page_num = clamp(pn, 1, num_pages)

	if(href_list["page"])
		if(num_pages == 0)
			page_num = 1
		else
			page_num = clamp(text2num(href_list["page"]), 1, num_pages)
	if(href_list["settitle"])
		var/newtitle = tgui_input_text(usr, "Введите название книги:")
		if(newtitle)
			query.title = sanitize(newtitle)
		else
			query.title = null
	if(href_list["setcategory"])
		var/newcategory = choose_category(usr, list("Any") + GLOB.library_section_names, "Выберите категорию для поиска:")
		if(newcategory == "Any")
			query.category = null
		else if(newcategory)
			query.category = sanitize(newcategory)
	if(href_list["setauthor"])
		var/newauthor = tgui_input_text(usr, "Введите имя автора:")
		if(newauthor)
			query.author = sanitize(newauthor)
		else
			query.author = null

	if(href_list["search"])
		num_results = src.get_num_results()
		num_pages = ceil(num_results/LIBRARY_BOOKS_PER_PAGE)
		page_num = 1

		screenstate = 4
	if(href_list["del"])
		if(!check_rights(R_ADMIN) || !usr.client.holder.CheckAdminHref(href, href_list))
			return
		var/datum/cachedbook/target = getBookByID(href_list["del"]) // Sanitized in getBookByID
		var/ans = alert(usr, "Вы уверены, что хотите удалить книгу \"[target.title]\" автора [target.author]? Это действие необратимо.", "Библиотека", "Да", "Нет")
		if(ans=="Да")
			var/datum/db_query/query = SSdbcore.NewQuery("DELETE FROM [format_table_name("library")] WHERE id=:id", list(
				"id" = text2num(target.id)
			))
			if(!query.warn_execute())
				qdel(query)
				return
			qdel(query)
			log_admin("LIBRARY: [key_name(usr)] has deleted \"[target.title]\", by [target.author] ([target.ckey])!")
			message_admins("[key_name_admin(usr)] has deleted \"[target.title]\", by [target.author] ([target.ckey])!")
			src.updateUsrDialog()
			return

	if(href_list["delbyckey"])
		if(!check_rights(R_ADMIN) || !usr.client.holder.CheckAdminHref(href, href_list))
			return
		var/tckey = ckey(href_list["delbyckey"])
		var/ans = alert(usr,"Вы уверены, что хотите удалить все книги пользователя [tckey]? Это действие необратимо.", "Библиотека", "Да", "Нет")
		if(ans=="Да")
			var/datum/db_query/query = SSdbcore.NewQuery("DELETE FROM [format_table_name("library")] WHERE ckey=:ckey", list(
				"ckey" = tckey
			))
			if(!query.warn_execute())
				qdel(query)
				return

			if(query.affected == 0)
				to_chat(usr, span_danger("Подходящие записи не найдены."))
				qdel(query)
				return
			qdel(query)
			log_admin("LIBRARY: [key_name(usr)] has deleted [query.affected] books written by [tckey]!")
			message_admins("[key_name_admin(usr)] has deleted [query.affected] books written by [tckey]!")
			src.updateUsrDialog()
			return

	if(href_list["flag"])
		if(!SSdbcore.IsConnected())
			alert("Связь с архивом прервана. Операция отменена.")
			return
		var/id = href_list["flag"]
		if(id)
			var/datum/cachedbook/B = getBookByID(id)
			if(B)
				if((tgui_alert(usr, "Вы уверены, что хотите пожаловаться на недопустимое содержание книги \"[B.title]\"?", "Жалоба на книгу №[B.id]", list("Да", "Нет"))) == "Да")
					GLOB.library_catalog.flag_book_by_id(usr, id)

	if(href_list["switchscreen"])
		switch(href_list["switchscreen"])
			if("0")
				screenstate = 0
			if("1")
				screenstate = 1
			if("2")
				screenstate = 2
			if("3")
				screenstate = 3
			if("4")
				screenstate = 4
			if("5")
				screenstate = 5
			if("6")
				if(COOLDOWN_FINISHED(src, bibledelay))
					var/obj/item/storage/bible/B = new /obj/item/storage/bible/copy(src.loc)
					if(SSticker && ( SSticker.Bible_icon_state && SSticker.Bible_item_state))
						B.icon_state = SSticker.Bible_icon_state
						B.item_state = SSticker.Bible_item_state
						B.name = SSticker.Bible_name
						B.deity_name = SSticker.Bible_deity_name
					COOLDOWN_START(src, bibledelay, BIBLE_COOLDOWN)
					return

				visible_message("Экран [declent_ru(GENITIVE)] мигает: \"Принтер библии сейчас недоступен. Немного подождите.\"")

			if("7")
				screenstate = 7
			if("8")
				screenstate = 8
	if(href_list["arccheckout"])
		if(obj_flags & EMAGGED)
			src.arcanecheckout = 1
		src.screenstate = 0
	if(href_list["increasetime"])
		checkoutperiod += 1
	if(href_list["decreasetime"])
		checkoutperiod -= 1
		if(checkoutperiod < 1)
			checkoutperiod = 1
	if(href_list["editbook"])
		buffer_book = tgui_input_text(usr, "Введите название книги:", max_length = MAX_MESSAGE_LEN)
	if(href_list["editmob"])
		buffer_mob = tgui_input_text(usr, "Введите имя читателя:", max_length = MAX_MESSAGE_LEN)
	if(href_list["checkout"])
		var/datum/borrowbook/b = new /datum/borrowbook
		b.bookname = sanitize(buffer_book)
		b.mobname = sanitize(buffer_mob)
		b.getdate = world.time
		b.duedate = world.time + (checkoutperiod * 600)
		checkouts.Add(b)
	if(href_list["checkin"])
		var/datum/borrowbook/b = locateUID(href_list["checkin"])
		checkouts.Remove(b)
	if(href_list["delbook"])
		var/obj/item/book/b = locateUID(href_list["delbook"])
		inventory.Remove(b)
	if(href_list["uploadauthor"])
		var/newauthor = tgui_input_text(usr, "Введите имя автора:", max_length = MAX_MESSAGE_LEN)
		if(newauthor && scanner)
			scanner.cache.author = newauthor
	if(href_list["uploadcategory"])
		var/newcategory = choose_category(usr, list("Fiction", "Non-Fiction", "Adult", "Reference", "Religion"), "Выберите категорию:")
		if(newcategory)
			upload_category = newcategory
	if(href_list["upload"])
		if(scanner)
			if(scanner.cache)
				var/choice = tgui_alert(usr, "Вы уверены, что хотите загрузить эту книгу в архив?", , list("Подтвердить", "Отмена"))
				if(choice == "Подтвердить")
					if(!SSdbcore.IsConnected())
						alert("Связь с архивом прервана. Операция отменена.")
					else
						var/datum/db_query/query = SSdbcore.NewQuery({"
							INSERT INTO [format_table_name("library")] (author, title, content, category, ckey, flagged)
							VALUES (:author, :title, :content, :category, :ckey, 0)"}, list(
								"author" = scanner.cache.author,
								"title" = scanner.cache.name,
								"content" = scanner.cache.dat,
								"category" = upload_category,
								"ckey" = usr.ckey
							))

						if(!query.warn_execute())
							qdel(query)
							return

						qdel(query)
						log_admin("[usr.name]/[usr.key] has uploaded the book titled [scanner.cache.name], [length(scanner.cache.dat)] characters in length")
						message_admins("[key_name_admin(usr)] has uploaded the book titled [scanner.cache.name], [length(scanner.cache.dat)] characters in length")

	if(href_list["id"])
		if(href_list["id"]=="-1")
			href_list["id"] = tgui_input_number(usr, "Введите номер книги SS13BN:", "Заказ книги")
			if(!href_list["id"])
				return

		if(!SSdbcore.IsConnected())
			alert("Связь с архивом прервана. Операция отменена.")
			return

		var/datum/cachedbook/newbook = getBookByID(href_list["id"]) // Sanitized in getBookByID
		if(!newbook)
			alert("Книга не найдена.")
			return
		if((newbook.forbidden == 2 && !(obj_flags & EMAGGED)) || newbook.forbidden == 1)
			alert("Эта книга запрещена к печати.")
			return

		if(!COOLDOWN_FINISHED(src, bibledelay))
			visible_message("Экран [declent_ru(GENITIVE)] мигает: \"Принтер недоступен. Подождите немного, прежде чем печатать снова.\"")
		else
			COOLDOWN_START(src, bibledelay, BOOK_COOLDOWN)
			make_external_book(newbook)
	if(href_list["manual"])
		if(!href_list["manual"]) return
		var/bookid = href_list["manual"]

		if(!SSdbcore.IsConnected())
			alert("Связь с архивом прервана. Операция отменена.")
			return

		var/datum/cachedbook/newbook = getBookByID("M[bookid]")
		if(!newbook)
			alert("Книга не найдена.")
			return
		if((newbook.forbidden == 2 && !(obj_flags & EMAGGED)) || newbook.forbidden == 1)
			alert("Эта книга запрещена к печати.")
			return

		if(!COOLDOWN_FINISHED(src, bibledelay))
			for(var/mob/V in hearers(src))
				V.show_message("Экран [declent_ru(GENITIVE)] мигает: \"Принтер недоступен. Подождите немного, прежде чем печатать снова.\"")
		else
			COOLDOWN_START(src, bibledelay, BOOK_COOLDOWN)
			make_external_book(newbook)

	src.add_fingerprint(usr)
	src.updateUsrDialog()
	return

/*
 * Library Scanner
 */

/obj/machinery/computer/library/checkout/proc/make_external_book(datum/cachedbook/newbook)
	if(!newbook || !newbook.id)
		return
	var/obj/item/book/B = new newbook.path(loc)

	if(!newbook.programmatic)
		B.name = "Book: [newbook.title]"
		B.title = newbook.title
		B.author = newbook.author
		B.dat = newbook.content
		B.icon_state = "book[rand(1,16)]"
		B.has_drm = TRUE
	visible_message("Принтер [declent_ru(GENITIVE)] гудит, выдавая полностью переплетённую книгу. Как это возможно?")

#undef BIBLE_COOLDOWN
#undef BOOK_COOLDOWN
