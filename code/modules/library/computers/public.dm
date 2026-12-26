/obj/machinery/computer/library/public

/obj/machinery/computer/library/public/attack_hand(mob/user)
	if(..())
		return
	interact(user)

/obj/machinery/computer/library/public/wrench_act(mob/living/user, obj/item/I)
	return default_unfasten_wrench(user, I)

/obj/machinery/computer/library/public/interact(mob/user)
	if(interact_check(user))
		return

	var/dat = "<div class='library-console'>"
	switch(screenstate)
		if(0)

			dat += {"<div class='library-group'>
				<h3>Настройки поиска</h3>
				<table class='library-fields'>
					<tr><td>Название</td><td><a href='byond://?src=[UID()];settitle=1'>[query.title || "Любое"]</a></td></tr>
					<tr><td>Категория</td><td><a href='byond://?src=[UID()];setcategory=1'>[category_label(query.category)]</a></td></tr>
					<tr><td>Автор</td><td><a href='byond://?src=[UID()];setauthor=1'>[query.author || "Любой"]</a></td></tr>
				</table>
				<div class='library-actions'><a class='library-primary' href='byond://?src=[UID()];search=1'>Начать поиск</a></div>
			</div>"}
		if(1)
			dat += "<div class='library-nav'><a href='byond://?src=[UID()];back=1'>Назад к поиску</a></div><h3>Результаты поиска</h3>"
			if(!SSdbcore.IsConnected())
				dat += "<div class='library-error'><b>ОШИБКА</b>: не удалось подключиться к внешнему архиву. Обратитесь к системному администратору.</div>"
			else if(num_results == 0)
				dat += "<div class='library-group library-muted'>Ничего не найдено.</div>"
			else
				var/pagelist = get_pagelist()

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
						<th>SS<sup>13</sup>BN</th>
						<th>Действия</th>
					</tr>"}
				for(var/datum/cachedbook/CB in get_page(page_num))
					dat += {"<tr>
						<td>[CB.author]</td>
						<td>[CB.title]</td>
						<td>[category_label(CB.category)]</td>
						<td>[CB.id]</td>
						<td class='library-result-actions'><a href="byond://?src=[UID()];flag=[CB.id]">\[[CB.flagged ? "Отмечено" : "Пожаловаться"]\]</a></td>
					</tr>"}

				dat += "</table><br />[pagelist]"
	dat += "</div>"
	var/datum/browser/B = new /datum/browser(user, "library", "Библиотечный архив")
	B.set_content(dat)
	B.add_stylesheet("dark_inputs", "html/dark_inputs.css")
	B.add_stylesheet("library_console", "html/css/library.css")
	B.open()

/obj/machinery/computer/library/public/Topic(href, href_list)
	if(..())
		close_window(usr, "publiclibrary")
		onclose(usr, "publiclibrary")
		return

	if(href_list["pagenum"])
		if(!num_pages)
			page_num = 1
		else
			var/pn = text2num(href_list["pagenum"])
			if(!isnull(pn))
				page_num = clamp(pn, 1, num_pages)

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

	if(href_list["page"])
		if(num_pages == 0)
			page_num = 1
		else
			page_num = clamp(text2num(href_list["page"]), 1, num_pages)

	if(href_list["search"])
		num_results = src.get_num_results()
		num_pages = ceil(num_results/LIBRARY_BOOKS_PER_PAGE)
		page_num = 1

		screenstate = 1

	if(href_list["back"])
		screenstate = 0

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

	add_fingerprint(usr)
	updateUsrDialog()
	return
