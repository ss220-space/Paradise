GLOBAL_LIST_INIT(atmos_pipe_recipes, list(
	"Pipes" = list(
		new /datum/pipe_info/pipe("Pipe", /obj/machinery/atmospherics/pipe/smart, TRUE),
		new /datum/pipe_info/pipe("Layer Adapter", /obj/machinery/atmospherics/pipe/layer_manifold, TRUE),
		new /datum/pipe_info/pipe("Color Adapter", /obj/machinery/atmospherics/pipe/color_adapter, TRUE),
		new /datum/pipe_info/pipe/bridge_pipe,
		new /datum/pipe_info/pipe/multiz_connector,
	),
	"Binary" = list(
		new /datum/pipe_info/pipe/manual_valve,
		new /datum/pipe_info/pipe/digital_valve,
		new /datum/pipe_info/pipe/gas_pump,
		new /datum/pipe_info/pipe/volume_pump,
		new /datum/pipe_info/pipe/passive_gate,
		new /datum/pipe_info/pipe/pressure_valve,
		new /datum/pipe_info/pipe/temperature_gate,
		new /datum/pipe_info/pipe/temperature_pump,
	),
	"Devices" = list(
		new /datum/pipe_info/pipe("Gas Filter", /obj/machinery/atmospherics/components/trinary/filter, TRUE),
		new /datum/pipe_info/pipe("Gas Mixer", /obj/machinery/atmospherics/components/trinary/mixer, TRUE),
		new /datum/pipe_info/pipe("Connector", /obj/machinery/atmospherics/components/unary/portables_connector, TRUE),
		new /datum/pipe_info/pipe("Injector", /obj/machinery/atmospherics/components/unary/outlet_injector, TRUE),
		new /datum/pipe_info/pipe("Scrubber", /obj/machinery/atmospherics/components/unary/vent_scrubber, TRUE),
		new /datum/pipe_info/pipe/vent,
		new /datum/pipe_info/pipe/passive_vent,
		new /datum/pipe_info/pipe/manual_tvalve,
		new /datum/pipe_info/pipe/digital_tvalve,
		new /datum/pipe_info/meter,
		new /datum/pipe_info/sensor,
	),
	"Heat Exchange" = list(
		new /datum/pipe_info/pipe("Pipe", /obj/machinery/atmospherics/pipe/heat_exchanging/simple, FALSE),
		new /datum/pipe_info/pipe("Manifold", /obj/machinery/atmospherics/pipe/heat_exchanging/manifold, FALSE),
		new /datum/pipe_info/pipe("4-Way Manifold", /obj/machinery/atmospherics/pipe/heat_exchanging/manifold4w, FALSE),
		new /datum/pipe_info/pipe("Junction", /obj/machinery/atmospherics/pipe/heat_exchanging/junction, FALSE),
		new /datum/pipe_info/pipe/heat_exchanger,
	)
))

GLOBAL_LIST_INIT(disposal_pipe_recipes, list(
	"Disposal Pipes" = list(
		new /datum/pipe_info/disposal("Pipe", /obj/structure/disposalpipe/segment, PIPE_BENDABLE),
		new /datum/pipe_info/disposal("Junction", /obj/structure/disposalpipe/junction, PIPE_TRIN_M),
		new /datum/pipe_info/disposal("Y-Junction", /obj/structure/disposalpipe/junction/yjunction),
		new /datum/pipe_info/disposal("Sort Junction", /obj/structure/disposalpipe/sortjunction, PIPE_TRIN_M),
		new /datum/pipe_info/disposal("Rotator", /obj/structure/disposalpipe/rotator, PIPE_ONEDIR_FLIPPABLE),
		new /datum/pipe_info/disposal("Trunk", /obj/structure/disposalpipe/trunk),
		new /datum/pipe_info/disposal("Down Turn", /obj/structure/disposalpipe/trunk/multiz/down),
		new /datum/pipe_info/disposal("Up Turn", /obj/structure/disposalpipe/trunk/multiz),
		new /datum/pipe_info/disposal("Bin", /obj/machinery/disposal, PIPE_ONEDIR),
		new /datum/pipe_info/disposal("Outlet", /obj/structure/disposaloutlet),
		new /datum/pipe_info/disposal("Chute", /obj/machinery/disposal/deliveryChute),
	)
))

GLOBAL_LIST_INIT(logistics_pipe_recipes, list(
	"Logistics Pipes" = list(
		new /datum/pipe_info/logistics("Pipe", /obj/structure/logistics_pipe/segment, PIPE_BENDABLE),
		new /datum/pipe_info/logistics("Junction", /obj/structure/logistics_pipe/junction, PIPE_TRIN_M),
		new /datum/pipe_info/logistics("Y-Junction", /obj/structure/logistics_pipe/junction/yjunction),
		new /datum/pipe_info/logistics("Trunk", /obj/structure/logistics_pipe/trunk),
	)
))
