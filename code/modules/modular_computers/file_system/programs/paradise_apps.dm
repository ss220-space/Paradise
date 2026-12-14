/datum/computer_file/program/supply_journal
	filename = "supplyjournal"
	filedesc = "Журнал поставок"
	extended_desc = "Показывает движение шаттла снабжения, заявки и одобренные заказы."
	downloader_category = PROGRAM_CATEGORY_SUPPLY
	program_icon = "truck"
	tgui_id = "NtosSupplyJournal"
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	download_access = list(ACCESS_CARGO)
	size = 3

/datum/computer_file/program/supply_journal/ui_data(mob/user)
	return list("supply" = get_supply_journal_data())

/datum/computer_file/program/janitor_locator
	filename = "janitorlocator"
	filedesc = "Локатор уборщика"
	extended_desc = "Показывает расположение уборочного инвентаря и чистоботов."
	downloader_category = PROGRAM_CATEGORY_SERVICE
	program_icon = "broom"
	tgui_id = "NtosJanitorLocator"
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	download_access = list(ACCESS_JANITOR)
	size = 3

/datum/computer_file/program/janitor_locator/ui_data(mob/user)
	return list("janitor" = get_janitor_locator_data(computer))
