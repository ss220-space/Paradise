/mob/living/simple_animal/pet/sloth
	name = "sloth"
	desc = "Очаровательный сонный зверёк."
	icon_state = "sloth"
	icon_living = "sloth"
	icon_dead = "sloth_dead"
	speak = list("А-а-ах")
	speak_emote = list("позёвывает", "сонливо произносит")
	emote_hear = list("похрапывает", "зевает")
	emote_see = list("подрёмывает", "сонно оглядывается")
	tts_seed = "Peon"
	speak_chance = 1
	turns_per_move = 5
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat = 3)
	response_help = "гладит"
	response_disarm = "осторожно отодвигает"
	response_harm = "пинает"
	gold_core_spawnable = FRIENDLY_SPAWN
	health = 50
	maxHealth = 50
	speed = 2
	footstep_type = FOOTSTEP_MOB_CLAW
	holder_type = /obj/item/holder/sloth

/mob/living/simple_animal/pet/sloth/get_ru_names_cached()
	if(name != initial(name))
		return null
	return ..()

/mob/living/simple_animal/pet/sloth/get_ru_names()
	return alist(
		NOMINATIVE = "ленивец",
		GENITIVE = "ленивца",
		DATIVE = "ленивцу",
		ACCUSATIVE = "ленивца",
		INSTRUMENTAL = "ленивцем",
		PREPOSITIONAL = "ленивце",
	)

//Cargo Sloth
/mob/living/simple_animal/pet/sloth/paperwork
	name = "Paperwork"
	desc = "Любимый ленивец отдела снабжения. Примерно так же полезен, как и остальные грузчики."
	unique_pet = TRUE
	gold_core_spawnable = NO_SPAWN
	icon_state = "cool_sloth"
	icon_living = "cool_sloth"
	icon_dead = "cool_sloth_dead"

/mob/living/simple_animal/pet/sloth/paperwork/get_ru_names()
	return alist(
		NOMINATIVE = "Пейперворк",
		GENITIVE = "Пейперворка",
		DATIVE = "Пейперворку",
		ACCUSATIVE = "Пейперворка",
		INSTRUMENTAL = "Пейперворком",
		PREPOSITIONAL = "Пейперворке",
	)
