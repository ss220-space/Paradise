/datum/computer_file/program/pda_utility/scanner/dna
	filename = "dnascan"
	filedesc = "Сканер ДНК"
	program_icon = "dna"
	extended_desc = "Считывает отпечатки пальцев у людей и обнаруживает следы крови."
	downloader_category = PROGRAM_CATEGORY_EQUIPMENT
	download_access = list(ACCESS_FORENSICS_LOCKERS)
	scanner_type = /datum/data/pda/utility/scanmode/ntos_dna

/datum/data/pda/utility/scanmode/ntos_dna
	base_name = "Сканер ДНК"

/datum/data/pda/utility/scanmode/ntos_dna/scan_mob(mob/living/target, mob/living/user)
	if(ishuman(target))
		var/mob/living/carbon/human/human = target
		if(human.dna)
			to_chat(user, span_notice("Отпечатки пальцев [human]: [md5(human.dna.uni_identity)]."))
		else
			to_chat(user, span_notice("Отпечатки пальцев не обнаружены."))

/datum/data/pda/utility/scanmode/ntos_dna/scan_atom(atom/target, mob/user)
	to_chat(user, span_notice(length(target.blood_DNA) ? "Обнаружены следы крови." : "Следы крови не обнаружены."))
