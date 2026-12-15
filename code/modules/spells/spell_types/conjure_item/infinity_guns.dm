/datum/action/cooldown/spell/conjure_item/infinity_guns
	name = "Слабый призыв оружия"
	english_name = "Lesser Summon Guns"
	desc = "Зачем перезаряжаться, если оружие бесконечно? Призывает непрерывный поток винтовок. Для использования нужны свободные руки."
	cooldown_time = 60 SECONDS
	cooldown_reduction_per_rank = 11.8 SECONDS //Gun wizard
	delete_old = FALSE
	button_icon_state = "bolt_action"
	item_type = /obj/item/gun/projectile/shotgun/boltaction/enchanted
