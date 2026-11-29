#define GNASHING_RANGE 7

/// Caused by dirty food. Makes you growl at people and bite them spontaneously.
/datum/disease/virus/carpellosis
	name = "Carpellosis"
	desc = "An angry space carp inside has infested the host's stomach, \
		leading to an uncontrollable urge to gnash at people and wag your tail."
	form = "Parasite"
	agent = "Carp Ella"
	cure_text = /datum/reagent/chlorine::name
	cures = list(/datum/reagent/chlorine)
	infectable_mobtypes = list(/mob/living/carbon/human)
	spread_flags = NON_CONTAGIOUS
	severity = DISEASE_SEVERITY_MEDIUM
	max_stages = 5
	/// The chance of Carp Ella to spawn on cure
	var/ella_spawn_chance = 10
	/// Whether the max stage was achieved in disease lifecycle
	var/max_stage_reached = FALSE
	/// Carp ability gained on max stage
	var/datum/action/cooldown/mob_cooldown/lesser_carp_rift/rift_ability
	/// Whether the host has carp ability
	var/ability_granted = FALSE

/datum/disease/virus/carpellosis/stage_act(seconds_per_tick)
	. = ..()
	if(!.)
		return

	switch(stage)
		if(2)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS && affected_mob.get_bodypart(BODY_ZONE_TAIL))
				to_chat(affected_mob, span_warning("You want to wag your tail..."))
				affected_mob.emote("wag")
		if(3)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("You suddenly feel like swimming in space..."))
			else if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				affected_mob.visible_message("gnashes.", visible_message_flags = EMOTE_MESSAGE)
		if(4)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				gnash_someone()
			else if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				affected_mob.visible_message("gnashes.", visible_message_flags = EMOTE_MESSAGE)
		if(5)
			max_stage_reached = TRUE
			grant_ability()
			if(SPT_PROB(2, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				gnash_someone()
			else if(SPT_PROB(2, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				affected_mob.visible_message("gnashes.", visible_message_flags = EMOTE_MESSAGE)

/datum/disease/virus/carpellosis/Destroy()
	if(ability_granted)
		QDEL_NULL(rift_ability)
	return ..()

/datum/disease/virus/carpellosis/cure(id = type, need_immunity = TRUE)
	if(ability_granted)
		rift_ability.Remove(affected_mob)
	if(max_stage_reached && prob(ella_spawn_chance))
		to_chat(affected_mob, span_warning("Something comes out of you!"))
		new /mob/living/simple_animal/hostile/carp/ella(affected_mob.loc)
	return ..()

/datum/disease/virus/carpellosis/proc/grant_ability()
	if(ability_granted)
		return
	rift_ability = new(src)
	rift_ability.Grant(affected_mob)
	rift_ability.HideFrom(affected_mob)
	ability_granted = TRUE

/datum/disease/virus/carpellosis/proc/find_nearby_human()
	var/list/surroundings = orange(GNASHING_RANGE, affected_mob)
	for(var/mob/living/carbon/human/human as anything in typecache_filter_list(surroundings, typecacheof(/mob/living/carbon/human)))
		if(!IS_DEAD_OR_FAKING(human))
			return human

/datum/disease/virus/carpellosis/proc/gnash_someone()
	set waitfor = FALSE

	var/mob/living/carbon/human/target = find_nearby_human()
	if(isnull(target) || !affected_mob.get_bodypart(BODY_ZONE_HEAD)) // Need mouth to gnash
		to_chat(affected_mob, span_warning("You want to gnash at someone..."))
		return
	to_chat(affected_mob, span_warning("[target.name] makes you angry for some reason..."))
	if(ability_granted && !affected_mob.Adjacent(target))
		rift_ability.Trigger(target = target)
	affected_mob.face_atom(target)
	if(affected_mob.Adjacent(target))
		affected_mob.a_intent = INTENT_HARM
		target.attack_animal(affected_mob)
	else
		affected_mob.visible_message("gnashes at [target.name].", visible_message_flags = EMOTE_MESSAGE)

#undef GNASHING_RANGE
