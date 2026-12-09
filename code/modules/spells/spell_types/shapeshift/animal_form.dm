/datum/action/cooldown/spell/shapeshift/animal_form
	name = "Изменение формы"
	english_name = "Shapechange"
	desc = "На время примите облик другого существа, чтобы использовать его природные способности. Сделанный выбор изменить нельзя."
	cooldown_time = 20 SECONDS
	cooldown_reduction_per_rank = 3.75 SECONDS
	invocation = "RAC'WA NO!"
	invocation_type = INVOCATION_SHOUT
	var/chosen = FALSE
	possible_shapes = list(
		/mob/living/simple_animal/mouse,
		/mob/living/simple_animal/pet/dog/corgi,
		/mob/living/simple_animal/hostile/construct/armoured,
	)
