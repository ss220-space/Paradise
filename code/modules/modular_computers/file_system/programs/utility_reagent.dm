/datum/computer_file/program/pda_utility/scanner/reagent
	filename = "reagentscan"
	filedesc = "Сканер реагентов"
	program_icon = "flask"
	extended_desc = "Показывает список реагентов в объекте, а для крови — её группу и вид донора."
	downloader_category = PROGRAM_CATEGORY_SCIENCE
	download_access = list(ACCESS_CHEMISTRY)
	scanner_type = /datum/data/pda/utility/scanmode/reagent
