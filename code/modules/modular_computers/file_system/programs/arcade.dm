/datum/computer_file/program/arcade
	filename = "dsarcade"
	filedesc = "Аркада Donksoft"
	program_open_overlay = "arcade"
	extended_desc = "Пошаговая аркада Donksoft."
	downloader_category = PROGRAM_CATEGORY_GAMES
	size = 6
	tgui_id = "NtosArcade"
	program_icon = "gamepad"

	///Returns TRUE if the game is being played.
	var/game_active = TRUE
	///This disables buttom actions from having any impact if TRUE. Resets to FALSE when the player is allowed to make an action again.
	var/pause_state = FALSE
	var/boss_hp = 45
	var/boss_mp = 15
	var/player_hp = 30
	var/player_mp = 10
	var/heads_up = "Победите противника!"
	var/boss_name = "Приспешник Кубинского Пита"
	///Determines which boss image to use on the UI.
	var/boss_id = 1
/datum/computer_file/program/arcade/proc/game_check()
	if(boss_hp <= 0)
		heads_up = "Победа! [boss_name] повержен."
		game_active = FALSE
		program_open_overlay = "arcade_off"
		if(istype(computer))
			computer.update_icon()
	else if(player_hp <= 0 || player_mp <= 0)
		heads_up = "Поражение! Как же теперь выживет станция?"
		game_active = FALSE
		program_open_overlay = "arcade_off"
		if(istype(computer))
			computer.update_icon()

/datum/computer_file/program/arcade/proc/enemy_check()
	if(QDELETED(computer))
		return
	game_check()
	var/boss_attackamt = 0 //Spam protection from boss attacks as well.
	var/boss_mpamt = 0
	var/bossheal = 0
	if(pause_state == TRUE)
		boss_attackamt = rand(3,6)
		boss_mpamt = rand(2,4)
		bossheal = rand(4,6)
	if(game_active == FALSE)
		return
	if(boss_mp <= 5)
		heads_up = "У вас украли [boss_mpamt] ед. маны!"
		player_mp -= boss_mpamt
		boss_mp += boss_mpamt
	else if(boss_mp > 5 && boss_hp < 12)
		heads_up = "[boss_name] восстанавливает [bossheal] ед. здоровья!"
		boss_hp += bossheal
		boss_mp -= boss_mpamt
	else
		heads_up = "[boss_name] наносит вам [boss_attackamt] ед. урона!"
		player_hp -= boss_attackamt

	pause_state = FALSE
	game_check()

/datum/computer_file/program/arcade/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/ntos_arcade),
	)

/datum/computer_file/program/arcade/ui_data(mob/user)
	var/list/data = list()
	data["Hitpoints"] = boss_hp
	data["PlayerHitpoints"] = player_hp
	data["PlayerMP"] = player_mp
	data["GameActive"] = game_active
	data["PauseState"] = pause_state
	data["Status"] = heads_up
	data["BossID"] = "boss[boss_id].gif"
	return data

/datum/computer_file/program/arcade/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action == "Start_Game")
		if(game_active)
			return FALSE
		game_active = TRUE
		boss_hp = initial(boss_hp)
		boss_mp = initial(boss_mp)
		player_hp = initial(player_hp)
		player_mp = initial(player_mp)
		heads_up = "Ваш соперник — [boss_name]!"
		program_open_overlay = "arcade"
		boss_id = rand(1, 6)
		pause_state = FALSE
		return TRUE
	if(!game_active || pause_state)
		return FALSE
	switch(action)
		if("Attack")
			var/attack_amount = rand(2, 6)
			heads_up = "Вы нанесли [attack_amount] ед. урона."
			boss_hp -= attack_amount
		if("Heal")
			var/heal_amount = rand(6, 8)
			heads_up = "Вы восстановили [heal_amount] ед. здоровья."
			player_hp += heal_amount
			player_mp -= rand(1, 3)
		if("Recharge_Power")
			var/recharge_amount = rand(4, 7)
			heads_up = "Вы восстановили [recharge_amount] ед. маны."
			player_mp += recharge_amount
		else
			return FALSE
	pause_state = TRUE
	addtimer(CALLBACK(src, PROC_REF(enemy_check)), 1.5 SECONDS)
	return TRUE
