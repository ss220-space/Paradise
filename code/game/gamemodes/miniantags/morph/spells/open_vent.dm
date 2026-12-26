/datum/action/cooldown/spell/aoe/open_vent
	name = "Открыть вентиляцию"
	desc = "Выплюньте кислотную рвоту на ближайшие вентиляционные решётки или скрубберы. Кислоте потребуется некоторое время, чтобы подействовать. Нельзя использовать изнутри вентиляции."
	button_icon_state = "acid_vent"
	background_icon_state = "bg_morph"
	spell_requirements = NONE
	aoe_radius = 1
	cooldown_time = 10 SECONDS
	var/hunger_cost = 10
	/// Whether the morph is preparing this spell.
	var/casting = FALSE

/datum/action/cooldown/spell/aoe/open_vent/create_new_handler()
	var/datum/spell_handler/morph/handler = new
	handler.hunger_cost = hunger_cost
	return handler

/datum/action/cooldown/spell/aoe/open_vent/update_button_name(atom/movable/screen/movable/action_button/button, force = FALSE)
	name = "[initial(name)] ([hunger_cost])"
	return ..()

/datum/action/cooldown/spell/aoe/open_vent/get_things_to_cast_on(atom/center)
	var/list/targets = list()
	for(var/obj/machinery/atmospherics/unary/unary in view(aoe_radius, center))
		if(unary.welded && (istype(unary, /obj/machinery/atmospherics/unary/vent_pump) || istype(unary, /obj/machinery/atmospherics/unary/vent_scrubber)))
			targets += unary
	return targets

/datum/action/cooldown/spell/aoe/open_vent/before_cast(atom/cast_on)
	var/mob/living/simple_animal/hostile/morph/caster = owner
	if(casting || QDELETED(caster) || !ismorph(caster) || cast_on != caster || !isturf(caster.loc))
		return SPELL_CANCEL_CAST
	if(!length(get_things_to_cast_on(caster)))
		caster.balloon_alert(caster, "рядом нет вентиляции!")
		return SPELL_CANCEL_CAST

	casting = TRUE
	to_chat(caster, span_sinister("Вы начинаете изрыгать кислотную рвоту!"))
	caster.balloon_alert(caster, "подготовка...")
	var/completed = do_after(caster, 2 SECONDS, caster, DEFAULT_DOAFTER_IGNORE|DA_IGNORE_HELD_ITEM)
	if(QDELETED(src))
		return SPELL_CANCEL_CAST
	if(QDELETED(caster) || owner != caster)
		casting = FALSE
		return SPELL_CANCEL_CAST
	if(!completed)
		casting = FALSE
		caster.balloon_alert(caster, "отменено")
		return SPELL_CANCEL_CAST
	if(!IsAvailable(TRUE) || !isturf(caster.loc))
		casting = FALSE
		return SPELL_CANCEL_CAST
	if(!length(get_things_to_cast_on(caster)))
		casting = FALSE
		caster.balloon_alert(caster, "рядом нет вентиляции!")
		return SPELL_CANCEL_CAST

	. = ..()
	if(. & SPELL_CANCEL_CAST)
		casting = FALSE
		custom_handler?.revert_cast(caster, src)

/datum/action/cooldown/spell/aoe/open_vent/after_cast(atom/cast_on)
	casting = FALSE
	return ..()

/datum/action/cooldown/spell/aoe/open_vent/cast_on_thing_in_aoe(atom/victim, atom/caster)
	var/obj/machinery/atmospherics/unary/unary = victim
	if(QDELETED(unary) || !unary.welded)
		return
	unary.add_overlay(GLOB.acid_overlay)
	addtimer(CALLBACK(unary, TYPE_PROC_REF(/obj/machinery/atmospherics, set_welded), FALSE), 2 SECONDS)
	addtimer(CALLBACK(unary, TYPE_PROC_REF(/atom, cut_overlay), GLOB.acid_overlay), 2 SECONDS)
	playsound(unary, 'sound/items/welder.ogg', 100, TRUE)
