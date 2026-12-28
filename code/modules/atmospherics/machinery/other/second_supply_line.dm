// The second supply line of the station's air plant: another outlet on the nitrogen tank and on the air tank.
// It is built but off when the round starts, and doubles the air the station gets once the atmospheric technicians set it up.

/obj/machinery/atmospherics/unary/vent_pump/second_line
	name = "second nitrogen outlet"
	desc = "Забирает азот из хранилища во вторую линию снабжения. Включается с консоли хранилища."
	releasing = FALSE
	external_pressure_bound = 0
	external_pressure_bound_default = 0
	internal_pressure_bound = 4000
	internal_pressure_bound_default = 4000
	pressure_checks = ONLY_CHECK_INT_PRESSURE
	pressure_checks_default = ONLY_CHECK_INT_PRESSURE

/obj/machinery/atmospherics/unary/vent_pump/second_line/get_ru_names()
	return alist(
		NOMINATIVE = "второй выпуск азота",
		GENITIVE = "второго выпуска азота",
		DATIVE = "второму выпуску азота",
		ACCUSATIVE = "второй выпуск азота",
		INSTRUMENTAL = "вторым выпуском азота",
		PREPOSITIONAL = "втором выпуске азота",
	)

/obj/machinery/atmospherics/unary/vent_pump/second_line/update_name(updates)
	. = ..()
	name = initial(name)

/obj/machinery/atmospherics/unary/vent_pump/second_line/get_data()
	. = ..()
	.["name"] = DECLENT_RU_CAP(src, NOMINATIVE)

/obj/machinery/atmospherics/unary/vent_pump/high_volume/second_line
	name = "second air outlet"
	desc = "Забирает дыхательную смесь из хранилища во вторую линию снабжения. Включается с консоли хранилища."
	releasing = FALSE
	external_pressure_bound = 0
	external_pressure_bound_default = 0
	internal_pressure_bound = 2000
	internal_pressure_bound_default = 2000
	pressure_checks = ONLY_CHECK_INT_PRESSURE
	pressure_checks_default = ONLY_CHECK_INT_PRESSURE

/obj/machinery/atmospherics/unary/vent_pump/high_volume/second_line/get_ru_names()
	return alist(
		NOMINATIVE = "второй выпуск дыхательной смеси",
		GENITIVE = "второго выпуска дыхательной смеси",
		DATIVE = "второму выпуску дыхательной смеси",
		ACCUSATIVE = "второй выпуск дыхательной смеси",
		INSTRUMENTAL = "вторым выпуском дыхательной смеси",
		PREPOSITIONAL = "втором выпуске дыхательной смеси",
	)

/obj/machinery/atmospherics/unary/vent_pump/high_volume/second_line/update_name(updates)
	. = ..()
	name = initial(name)

/obj/machinery/atmospherics/unary/vent_pump/high_volume/second_line/get_data()
	. = ..()
	.["name"] = DECLENT_RU_CAP(src, NOMINATIVE)

/// Separates the second line from the first one until the technicians open it
/obj/machinery/atmospherics/binary/valve/digital/second_line
	name = "second line valve"
	desc = "Подключает вторую линию снабжения к первой. В начале смены закрыт."

/obj/machinery/atmospherics/binary/valve/digital/second_line/get_ru_names()
	return alist(
		NOMINATIVE = "главный вентиль второй линии",
		GENITIVE = "главного вентиля второй линии",
		DATIVE = "главному вентилю второй линии",
		ACCUSATIVE = "главный вентиль второй линии",
		INSTRUMENTAL = "главным вентилем второй линии",
		PREPOSITIONAL = "главном вентиле второй линии",
	)

/// Lets the technicians work on a part of the second line; open unless a fault closed it
/obj/machinery/atmospherics/binary/valve/open/second_line
	name = "second line shutoff valve"
	desc = "Перекрывает вторую линию снабжения на время ремонта. Обычно открыт."

/obj/machinery/atmospherics/binary/valve/open/second_line/get_ru_names()
	return alist(
		NOMINATIVE = "отсечной вентиль второй линии",
		GENITIVE = "отсечного вентиля второй линии",
		DATIVE = "отсечному вентилю второй линии",
		ACCUSATIVE = "отсечной вентиль второй линии",
		INSTRUMENTAL = "отсечным вентилем второй линии",
		PREPOSITIONAL = "отсечном вентиле второй линии",
	)

/obj/machinery/atmospherics/binary/pump/on/second_line
	name = "second line pump"
	desc = "Прокачивает газ по второй линии снабжения. Рабочее давление — 4500 кПа."
	target_pressure = MAX_OUTPUT_PRESSURE

/obj/machinery/atmospherics/binary/pump/on/second_line/get_ru_names()
	return alist(
		NOMINATIVE = "насос второй линии",
		GENITIVE = "насоса второй линии",
		DATIVE = "насосу второй линии",
		ACCUSATIVE = "насос второй линии",
		INSTRUMENTAL = "насосом второй линии",
		PREPOSITIONAL = "насосе второй линии",
	)

/// Joins the waste line to the pipe that leads to space, past the filters
/obj/machinery/atmospherics/binary/valve/digital/waste_bypass
	name = "filter bypass valve"
	desc = "Отправляет отходы в космос мимо фильтров. Обычно закрыт."

/obj/machinery/atmospherics/binary/valve/digital/waste_bypass/get_ru_names()
	return alist(
		NOMINATIVE = "вентиль обхода фильтров",
		GENITIVE = "вентиля обхода фильтров",
		DATIVE = "вентилю обхода фильтров",
		ACCUSATIVE = "вентиль обхода фильтров",
		INSTRUMENTAL = "вентилем обхода фильтров",
		PREPOSITIONAL = "вентиле обхода фильтров",
	)
