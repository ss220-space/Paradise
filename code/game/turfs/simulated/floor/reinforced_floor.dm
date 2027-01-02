/turf/simulated/floor/engine
	name = "reinforced floor"
	desc = "Чрезвычайно прочный."
	icon_state = "engine"
	heat_capacity = INFINITY
	explosion_vertical_block = 2
	floor_tile = /obj/item/stack/rods
	footstep = FOOTSTEP_PLATING
	var/insulated = FALSE

/turf/simulated/floor/engine/get_ru_names()
	return alist(
		NOMINATIVE = "укрепленный пол",
		GENITIVE = "укрепленного пола",
		DATIVE = "укрепленному полу",
		ACCUSATIVE = "укрепленный пол",
		INSTRUMENTAL = "укрепленным полом",
		PREPOSITIONAL = "укрепленном поле",
	)

/turf/simulated/floor/engine/examine(mob/user)
	. += ..()
	. += span_notice("Армирующие стержни надёжно <b>затянуты</b> на месте.")

/turf/simulated/floor/engine/break_tile()
	return //unbreakable

/turf/simulated/floor/engine/burn_tile()
	return //unburnable

/turf/simulated/floor/engine/make_plating(make_floor_tile = FALSE, mob/user, force = FALSE)
	if(force)
		..(make_floor_tile, user)
	return //unplateable

/turf/simulated/floor/engine/attack_hand(mob/user)
	user.Move_Pulled(src)

/turf/simulated/floor/engine/pry_tile(obj/item/C, mob/user, silent = FALSE)
	return

/turf/simulated/floor/engine/acid_act(acidpwr, acid_volume)
	acidpwr = min(acidpwr, 50) //we reduce the power so reinf floor never get melted.
	. = ..()

/turf/simulated/floor/engine/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 3 SECONDS, volume = I.tool_volume) || !istype(src, /turf/simulated/floor/engine))
		return .
	make_plating(make_floor_tile = FALSE, force = TRUE)
	var/obj/item/stack/rods/rods = new(src, 2)
	rods.add_fingerprint(user)

/turf/simulated/floor/engine/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(I, /obj/item/stack/sheet/plasteel)) //Insulating the floor
		add_fingerprint(user)
		var/obj/item/stack/sheet/plasteel/plasteel = I
		if(insulated)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] уже изолирован!"))
			return .
		if(plasteel.get_amount() < 1)
			to_chat(user, span_warning("Вам нужен хотя бы один лист пластали, чтобы сделать это!"))
			return .
		to_chat(user, span_notice("Вы начинаете изолировать [declent_ru(ACCUSATIVE)]..."))
		if(!do_after(user, 4 SECONDS * plasteel.toolspeed, src, category = DA_CAT_TOOL) || insulated || QDELETED(plasteel) || !plasteel.use(1))
			return .
		to_chat(user, span_notice("Вы заканчиваете изолировать [declent_ru(ACCUSATIVE)]."))
		ChangeTurf(/turf/simulated/floor/engine/insulated)
		return .|ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/engine/ex_act(severity, target)
	switch(severity)
		if(EXPLODE_DEVASTATE)
			ChangeTurf(baseturf)
		if(EXPLODE_HEAVY)
			if(prob(50))
				ChangeTurf(baseturf)

/turf/simulated/floor/engine/blob_consume()
	ChangeTurf(baseturf)

/turf/simulated/floor/engine/cult
	name = "engraved floor"
	icon_state = "cult"
	var/holy = FALSE

/turf/simulated/floor/engine/cult/get_ru_names()
	return alist(
		NOMINATIVE = "гравированный пол",
		GENITIVE = "гравированного пола",
		DATIVE = "гравированному полу",
		ACCUSATIVE = "гравированный пол",
		INSTRUMENTAL = "гравированным полом",
		PREPOSITIONAL = "гравированном поле",
	)

/turf/simulated/floor/engine/cult/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_ICON_STATE)

/turf/simulated/floor/engine/cult/update_icon_state()
	if(SSticker?.cultdat && !holy)
		icon_state = SSticker.cultdat.cult_floor_icon_state
		return
	icon_state = initial(icon_state)

/turf/simulated/floor/engine/cult/narsie_act()
	return

/turf/simulated/floor/engine/cult/ratvar_act()
	. = ..()
	if(istype(src, /turf/simulated/floor/engine/cult)) //if we haven't changed type
		var/previouscolor = color
		color = "#FAE48C"
		animate(src, color = previouscolor, time = 0.8 SECONDS)

/turf/simulated/floor/engine/cult/holy
	icon_state = "holy"
	holy = TRUE

/turf/simulated/floor/engine/cult/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

//air filled floors; used in atmos pressure chambers

/turf/simulated/floor/engine/n20
	name = "N2O floor"
	initial_gas_mix = ATMOS_TANK_N2O

/turf/simulated/floor/engine/co2
	name = "CO2 floor"
	initial_gas_mix = ATMOS_TANK_CO2

/turf/simulated/floor/engine/plasma
	name = "plasma floor"
	initial_gas_mix = ATMOS_TANK_PLASMA

/turf/simulated/floor/engine/o2
	name = "O2 floor"
	initial_gas_mix = ATMOS_TANK_O2

/turf/simulated/floor/engine/n2
	name = "N2 floor"
	initial_gas_mix = ATMOS_TANK_N2

/turf/simulated/floor/engine/bz
	name = "BZ floor"
	initial_gas_mix = ATMOS_TANK_BZ

/turf/simulated/floor/engine/freon
	name = "Freon floor"
	initial_gas_mix = ATMOS_TANK_FREON

/turf/simulated/floor/engine/halon
	name = "Halon floor"
	initial_gas_mix = ATMOS_TANK_HALON

/turf/simulated/floor/engine/healium
	name = "Healium floor"
	initial_gas_mix = ATMOS_TANK_HEALIUM

/turf/simulated/floor/engine/h2
	name = "H2 floor"
	initial_gas_mix = ATMOS_TANK_H2

/turf/simulated/floor/engine/hypernoblium
	name = "Hyper-Noblium floor"
	initial_gas_mix = ATMOS_TANK_HYPERNOBLIUM

/turf/simulated/floor/engine/miasma
	name = "Miasma floor"
	initial_gas_mix = ATMOS_TANK_MIASMA

/turf/simulated/floor/engine/nitrium
	name = "Nitrium floor"
	initial_gas_mix = ATMOS_TANK_NITRIUM

/turf/simulated/floor/engine/pluoxium
	name = "Pluoxium floor"
	initial_gas_mix = ATMOS_TANK_PLUOXIUM

/turf/simulated/floor/engine/proto_nitrate
	name = "Proto-Nitrate floor"
	initial_gas_mix = ATMOS_TANK_PROTO_NITRATE

/turf/simulated/floor/engine/tritium
	name = "Tritium floor"
	initial_gas_mix = ATMOS_TANK_TRITIUM

/turf/simulated/floor/engine/h2o
	name = "H2O floor"
	initial_gas_mix = ATMOS_TANK_H2O

/turf/simulated/floor/engine/zauker
	name = "Zauker floor"
	initial_gas_mix = ATMOS_TANK_ZAUKER

/turf/simulated/floor/engine/helium
	name = "Helium floor"
	initial_gas_mix = ATMOS_TANK_HELIUM

/turf/simulated/floor/engine/antinoblium
	name = "Anti-Noblium floor"
	initial_gas_mix = ATMOS_TANK_ANTINOBLIUM

/turf/simulated/floor/engine/air
	name = "air floor"
	initial_gas_mix = ATMOS_TANK_AIRMIX

/turf/simulated/floor/engine/singularity_pull(atom/singularity, current_size)
	..()
	if(current_size >= STAGE_FIVE)
		if(floor_tile)
			if(prob(30))
				make_plating(make_floor_tile = TRUE, force = TRUE)
		else if(prob(30))
			ReplaceWithLattice()

/turf/simulated/floor/engine/vacuum
	name = "vacuum floor"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/engine/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/engine/insulated
	name = "insulated reinforced floor"
	insulated = TRUE
	explosion_vertical_block = 3

/turf/simulated/floor/engine/insulated/vacuum
	name = "insulated vacuum floor"
	initial_gas_mix = AIRLESS_ATMOS
