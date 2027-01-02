/area/station/engineering
	ambience_index = AMBIENCE_ENGI
	sound_environment = SOUND_AREA_LARGE_ENCLOSED
	holomap_color = HOLOMAP_AREACOLOR_ENGINEERING

/area/station/engineering/engine
	name = "Engineering"
	icon_state = "engine_smes"

/area/station/engineering/engine/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/block_area_power_fail)

/area/station/engineering/engine/reactor
	name = "Fission Reactor"
	icon_state = "engine_nuke"

/area/station/engineering/monitor
	name = "Engineering Monitoring Room"
	icon_state = "engine_control"

/area/station/engineering/break_room
	name = "Engineering Foyer"
	icon_state = "engine"
	sound_environment = SOUND_AREA_SMALL_ENCLOSED

/area/station/engineering/transit_tube
	name = "AI Sattelit Access Point"
	icon_state = "engine"

/area/station/engineering/storage
	name = "Engineering Hardsuit Storage"
	icon_state = "storage"

/area/station/engineering/supermatter/room
	name = "Engineering Control Room"
	icon_state = "engine_control"

/area/station/engineering/gravity_generator
	name = "Gravity Generator"
	icon_state = "engine"

/area/station/engineering/mechanic_workshop
	name = "Mechanic Workshop"
	icon_state = "engine"
	holomap_color = HOLOMAP_AREACOLOR_HANGAR

/area/station/engineering/mechanic_workshop/expedition
	name = "Hangar Expedition"

/area/station/engineering/mechanic_workshop/hangar
	name = "Hangаr Bay"

/area/station/engineering/supermatter/engine
	name = "Supermatter Engine"
	icon_state = "engine"
	sound_environment = SOUND_AREA_SMALL_ENCLOSED

/area/station/engineering/supermatter/engine/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/block_area_power_fail)

/area/station/engineering/atmos
	name = "Atmospherics"
	icon_state = "atmos"

/area/station/engineering/atmos/control
	name = "Atmospherics Control Room"
	sound_environment = SOUND_AREA_STANDARD_STATION

/area/station/engineering/atmos/distribution
	name = "Atmospherics Distribution Loop"

/area/station/engineering/atmos/mixing_atmos
	name = "Atmospherics Mixing Room"
	icon_state = "atmos_mixing"

/area/station/engineering/storage/tech
	name = "Technical Storage"
	icon_state = "auxstorage"

/area/station/engineering/storage/secure
	name = "Secure Storage"
	ambience_index = AMBIENCE_DANGER
