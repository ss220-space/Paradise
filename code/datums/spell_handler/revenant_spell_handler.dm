/datum/spell_handler/revenant
	var/essence_cost
	/// How long it reveals the revenant in deciseconds
	var/reveal
	/// How long it stuns the revenant in deciseconds
	var/stun

/datum/spell_handler/revenant/New(cost = 0, reveal_time = 8 SECONDS, stun_time = 2 SECONDS)
	essence_cost = cost
	reveal = reveal_time
	stun = stun_time

/datum/spell_handler/revenant/can_cast(mob/user, show_message, datum/action/cooldown/spell/spell)
	if(!istype(user, /mob/living/simple_animal/revenant))
		return FALSE
	var/mob/living/simple_animal/revenant/caster = user
	if(caster.castcheck(essence_cost, show_message, FALSE))
		return TRUE
	return FALSE

/datum/spell_handler/revenant/spend_spell_cost(mob/user, datum/action/cooldown/spell/spell)
	var/mob/living/simple_animal/revenant/caster = user
	caster.change_essence_amount(-essence_cost, TRUE)

/datum/spell_handler/revenant/after_cast(list/targets, mob/user, datum/action/cooldown/spell/spell)
	. = ..()
	var/mob/living/simple_animal/revenant/caster = user
	caster.reveal(reveal)
	caster.stun(stun)
