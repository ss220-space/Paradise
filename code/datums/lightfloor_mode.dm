/// Singleton datum representing a visual and lighting mode for light floor tiles.
/datum/lightfloor_mode
	abstract_type = /datum/lightfloor_mode
	/// Display name of the mode shown in the radial menu.
	var/name
	/// Icon state applied to the floor tile when this mode is active.
	var/icon_state
	/// Hex color string or define used for the tile's light emission.
	var/light_color
	/// Legacy numeric state value mapped to this mode for backwards compatibility with existing maps.
	var/legacy_state

/datum/lightfloor_mode/cyan
	name = "Голубой"
	icon_state = "light_on"
	light_color = LIGHT_COLOR_BLUE
	legacy_state = 1

/datum/lightfloor_mode/white
	name = "Белый"
	icon_state = "light_on-w"
	light_color = COLOR_WHITE
	legacy_state = 2

/datum/lightfloor_mode/red
	name = "Красный"
	icon_state = "light_on-r"
	light_color = COLOR_SOFT_RED
	legacy_state = 3

/datum/lightfloor_mode/green
	name = "Зелёный"
	icon_state = "light_on-g"
	light_color = LIGHT_COLOR_ELECTRIC_GREEN
	legacy_state = 4

/datum/lightfloor_mode/yellow
	name = "Жёлтый"
	icon_state = "light_on-y"
	light_color = LIGHT_COLOR_DIM_YELLOW
	legacy_state = 5

/datum/lightfloor_mode/blue
	name = "Синий"
	icon_state = "light_on-b"
	light_color = LIGHT_COLOR_DARK_BLUE
	legacy_state = 6

/datum/lightfloor_mode/purple
	name = "Фиолетовый"
	icon_state = "light_on-p"
	light_color = LIGHT_COLOR_PURPLE
	legacy_state = 7

/datum/lightfloor_mode/rainbow
	name = "Радуга"
	icon_state = "light_on-cycle_all"
	light_color = COLOR_WHITE
	legacy_state = 8

/datum/lightfloor_mode/dancefloor_a
	name = "Танцпол А"
	icon_state = "light_on-dancefloor_A"
	light_color = COLOR_RED
	legacy_state = 9

/datum/lightfloor_mode/dancefloor_b
	name = "Танцпол Б"
	icon_state = "light_on-dancefloor_B"
	light_color = LIGHT_COLOR_DARK_BLUE
	legacy_state = 10
