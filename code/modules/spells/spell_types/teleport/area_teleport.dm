/datum/action/cooldown/spell/teleport/area_teleport/wizard
	name = "Телепортация"
	english_name = "Teleport"
	desc = "Это заклинание телепортирует вас в выбранную область."
	button_icon_state = "spell_teleport"
	sound = 'sound/magic/teleport_diss.ogg'
	cooldown_time = 1 MINUTES
	cooldown_reduction_per_rank = 10 SECONDS
	spell_max_level = 3
	invocation = "SCYAR NILA" // gets punctuation auto applied
	invocation_type = INVOCATION_SHOUT
	smoke_type = /datum/effect_system/fluid_spread/smoke
	smoke_range = 2
	post_teleport_sound = 'sound/magic/teleport_app.ogg'

