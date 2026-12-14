/datum/computer_file/program/pda_utility/honk
	filename = "honk"
	filedesc = "Хонк-синтезатор"
	program_icon = "smile"
	extended_desc = "Воспроизводит звук велосипедного клаксона раз в две секунды по нажатию."
	downloader_category = PROGRAM_CATEGORY_SERVICE
	download_access = list(ACCESS_CLOWN)
	/// Earliest time the synthesizer can honk again.
	COOLDOWN_DECLARE(honk_cooldown)

/datum/computer_file/program/pda_utility/honk/activate(mob/user)
	if(!computer || !COOLDOWN_FINISHED(src, honk_cooldown))
		return FALSE

	COOLDOWN_START(src, honk_cooldown, 2 SECONDS)
	playsound(computer.loc, 'sound/items/bikehorn.ogg', 50, TRUE)
	return TRUE
