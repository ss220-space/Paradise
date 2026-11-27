/// Caused by dirty food. Makes you vomit stars.
/datum/disease/virus/nebula_nausea
	name = "Космическая тошнота"
	desc = "Красоту космоса невозможно уместить внутри."
	form = "Состояние"
	agent = "Звезды"
	cure_text = /datum/reagent/space_cleaner::name
	cures = list(/datum/reagent/space_cleaner)
	infectable_mobtypes = list(/mob/living/carbon/human)
	spread_flags = NON_CONTAGIOUS
	severity = DISEASE_SEVERITY_MEDIUM
	max_stages = 5

/datum/disease/virus/nebula_nausea/stage_act()
	. = ..()
	if(!.)
		return
	switch(stage)
		if(2)
			if(prob(1) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Кажется, красота космоса нарушила твоё равновесие."))
		if(3)
			if(prob(1) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Твой желудок кружится в цветах, невидимых для человеческого глаза."))
		if(4)
			if(prob(1) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Такое чувство, будто ты паришь сквозь водоворот небесных цветов."))
		if(5)
			if(prob(1) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Твой желудок превратился в бурную туманность, кружащуюся калейдоскопическими узорами."))
			else
				affected_mob.vomit(vomit_flags = (MOB_VOMIT_MESSAGE | MOB_VOMIT_HARM), vomit_type = /obj/effect/decal/cleanable/vomit/spacematter, lost_nutrition = 10, distance = 2)
