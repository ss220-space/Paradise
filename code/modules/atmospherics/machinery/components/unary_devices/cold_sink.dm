/obj/machinery/atmospherics/components/unary/cold_sink
	icon = 'icons/obj/pipes_and_stuff/atmospherics/cold_sink.dmi'
	icon_state = "on_cool"
	density = TRUE

	name = "cold sink"
	desc = "Cools gas when connected to pipe network"

	var/current_temperature = T20C
	var/current_heat_capacity = 50000 //totally random

/obj/machinery/atmospherics/components/unary/cold_sink/update_icon_state()
	..()

	if(node)
		icon_state = "intact_[on?("on"):("off")]"
	else
		icon_state = "exposed"
		on = FALSE

/obj/machinery/atmospherics/components/unary/cold_sink/process_atmos(seconds)
	if(!on)
		return FALSE

	var/air_heat_capacity = air_contents.heat_capacity()
	var/combined_heat_capacity = current_heat_capacity + air_heat_capacity
	var/old_temperature = air_contents.temperature()

	if(combined_heat_capacity > 0)
		var/combined_energy = current_temperature * current_heat_capacity + air_heat_capacity * air_contents.temperature()
		air_contents.set_temperature(combined_energy / combined_heat_capacity)

	//todo: have current temperature affected. require power to bring down current temperature again

	if(abs(old_temperature - air_contents.temperature()) > 1)
		parent.update = TRUE
	return TRUE
