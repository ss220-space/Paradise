// MARK: Generic
/obj/item/gun/energy/laser
	name = "laser gun"
	desc = "A basic energy-based laser gun that fires concentrated beams of light which pass through glass and thin metal."
	icon_state = "lasergun"
	item_state = null
	materials = list(MAT_METAL=2000)
	origin_tech = "combat=4;magnets=2"
	ammo_type = list(/obj/item/ammo_casing/energy/laser)
	ammo_x_offset = 1
	shaded_charge = TRUE
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_RIFLE_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER | GUN_MODULE_CLASS_ENERGY_WEAPON
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 4, ATTACHMENT_OFFSET_Y = 8),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 9, ATTACHMENT_OFFSET_Y = -5),
	)

/obj/item/gun/energy/laser/sibyl/Initialize(mapload)
	. = ..()
	install_sibyl()

/obj/item/gun/energy/laser/hitscan/carbine/sibyl/Initialize(mapload)
	. = ..()
	install_sibyl()

// MARK: Practice
/obj/item/gun/energy/laser/practice
	name = "practice laser gun"
	desc = "A modified version of the basic laser gun, this one fires less concentrated energy bolts designed for target practice."
	icon_state = "laser"
	item_state = "laser"
	origin_tech = "combat=2;magnets=2"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/practice)
	clumsy_check = 0
	needs_permit = FALSE
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_NONE

// MARK: Retro
/obj/item/gun/energy/laser/retro
	name = "retro laser gun"
	icon_state = "retro"
	item_state = "laser"
	desc = "An older model of the basic lasergun, no longer used by Nanotrasen's private security or military forces. Nevertheless, it is still quite deadly and easy to maintain, making it a favorite amongst pirates and other outlaws."
	ammo_x_offset = 3
	accuracy = GUN_ACCURACY_PISTOL
	attachable_allowed = GUN_MODULE_CLASS_NONE

// MARK: Antique (Captain)
/obj/item/gun/energy/laser/captain
	name = "antique laser gun"
	icon_state = "caplaser"
	item_state = "caplaser"
	desc = "This is an antique laser gun. All craftsmanship is of the highest quality. It is decorated with assistant leather and chrome. The object menaces with spikes of energy. On the item is an image of Space Station 13. The station is exploding."
	force = 10
	origin_tech = null
	ammo_x_offset = 3
	selfcharge = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/high_risk = TRUE
	accuracy = GUN_ACCURACY_RIFLE
	weapon_weight = WEAPON_LIGHT
	attachable_allowed = GUN_MODULE_CLASS_NONE

/obj/item/gun/energy/laser/captain/Initialize(mapload, ...)
	. = ..()
	if(high_risk)
		AddElement(/datum/element/high_value_item)

/obj/item/gun/energy/laser/captain/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins)

/obj/item/gun/energy/laser/captain/scattershot
	name = "scatter shot laser rifle"
	icon_state = "lasercannon"
	item_state = "laser"
	desc = "An industrial-grade heavy-duty laser rifle with a modified laser lense to scatter its shot into multiple smaller lasers. The inner-core can self-charge for theorically infinite use."
	origin_tech = "combat=5;materials=4;powerstorage=4"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/scatter, /obj/item/ammo_casing/energy/laser)
	shaded_charge = FALSE
	high_risk = FALSE
	accuracy = GUN_ACCURACY_SHOTGUN

// MARK: Cyborg
/obj/item/gun/energy/laser/cyborg
	desc = "An energy-based laser gun that draws power from the cyborg's internal energy cell directly. So this is what freedom looks like?"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/cyborg)
	can_charge = FALSE
	origin_tech = null
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_NONE

/obj/item/gun/energy/laser/cyborg/newshot()
	..()
	robocharge()

/obj/item/gun/energy/laser/cyborg/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/empprotection, EMP_PROTECT_ALL)

/obj/item/gun/energy/laser/scatter
	name = "scatter laser gun"
	desc = "A laser gun equipped with a refraction kit that spreads bolts."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/scatter, /obj/item/ammo_casing/energy/laser)
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 4, ATTACHMENT_OFFSET_Y = 8),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 9, ATTACHMENT_OFFSET_Y = -5),
	)

// MARK: Laser cannon
/obj/item/gun/energy/lasercannon
	name = "accelerator laser cannon"
	gender = FEMALE
	desc = "Усовершенствованная лазерная пушка, наносящая тем больше урона, чем дальше находится цель."
	icon_state = "lasercannon"
	item_state = null
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	force = 10
	slot_flags = ITEM_SLOT_BACK
	can_holster = FALSE
	origin_tech = "combat=4;magnets=4;powerstorage=3"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/accelerator)
	ammo_x_offset = 3
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_RIFLE_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = 7),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 9, ATTACHMENT_OFFSET_Y = -7),
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/gun/energy/lasercannon/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/gun/energy/lasercannon/get_ru_names()
	if(initial(name) != /obj/item/gun/energy/lasercannon::name)
		return ..()
	return alist(
		NOMINATIVE = "ускорительная лазерная пушка",
		GENITIVE = "ускорительной лазерной пушки",
		DATIVE = "ускорительной лазерной пушке",
		ACCUSATIVE = "ускорительную лазерную пушку",
		INSTRUMENTAL = "ускорительной лазерной пушкой",
		PREPOSITIONAL = "ускорительной лазерной пушке",
	)

/obj/item/gun/energy/lasercannon/cyborg
	attachable_allowed = GUN_MODULE_CLASS_NONE

/obj/item/gun/energy/lasercannon/cyborg/newshot()
	..()
	robocharge()

/obj/item/gun/energy/lasercannon/cyborg/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/empprotection, EMP_PROTECT_ALL)

// MARK: X-ray
/obj/item/gun/energy/xray
	name = "x-ray laser gun"
	gender = MALE
	desc = "Мощный лазер, испускающий концентрированные рентгеновские лучи. Они проходят через твёрдые предметы, но ослабевают с расстоянием."
	icon_state = "xray"
	origin_tech = "combat=6;materials=4;magnets=4"
	ammo_type = list(/obj/item/ammo_casing/energy/xray)
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_RIFLE_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = 7),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 10, ATTACHMENT_OFFSET_Y = -7),
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/gun/energy/xray/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/gun/energy/xray/get_ru_names()
	if(initial(name) != /obj/item/gun/energy/xray::name)
		return ..()
	return alist(
		NOMINATIVE = "рентгеновский лазер",
		GENITIVE = "рентгеновского лазера",
		DATIVE = "рентгеновскому лазеру",
		ACCUSATIVE = "рентгеновский лазер",
		INSTRUMENTAL = "рентгеновским лазером",
		PREPOSITIONAL = "рентгеновском лазере",
	)

// MARK: Immolator
/obj/item/gun/energy/immolator
	name = "Immolator laser gun"
	gender = MALE
	desc = "Модифицированный лазер, испускающий концентрированные лучи повышенной интенсивности. Они воспламеняют цель, но требуют больше энергии на выстрел."
	icon_state = "immolator"
	item_state = "laser"
	ammo_type = list(/obj/item/ammo_casing/energy/immolator)
	origin_tech = "combat=4;magnets=4;powerstorage=3"
	shaded_charge = TRUE
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_RIFLE_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER | GUN_MODULE_CLASS_ENERGY_WEAPON
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = 7),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 10, ATTACHMENT_OFFSET_Y = -7),
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/gun/energy/immolator/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/gun/energy/immolator/get_ru_names()
	if(initial(name) != /obj/item/gun/energy/immolator::name)
		return ..()
	return alist(
		NOMINATIVE = "лазер \"Иммолятор\"",
		GENITIVE = "лазера \"Иммолятор\"",
		DATIVE = "лазеру \"Иммолятор\"",
		ACCUSATIVE = "лазер \"Иммолятор\"",
		INSTRUMENTAL = "лазером \"Иммолятор\"",
		PREPOSITIONAL = "лазере \"Иммолятор\"",
	)

/obj/item/gun/energy/immolator/multi
	name = "multi lens immolator cannon"
	desc = "A large laser cannon, similar to the Immolator Laser, with toggleable firemodes. It is frequently used by military-like forces through Nanotrasen."
	icon_state = "multilensimmolator"
	ammo_type = list(/obj/item/ammo_casing/energy/immolator/strong, /obj/item/ammo_casing/energy/immolator/scatter)
	origin_tech = "combat=5;magnets=5;powerstorage=4"
	accuracy = GUN_ACCURACY_RIFLE_LASER
	attachable_allowed = GUN_MODULE_CLASS_ENERGY_WEAPON

/obj/item/gun/energy/immolator/multi/sibyl/Initialize(mapload)
	. = ..()
	install_sibyl()

/obj/item/gun/energy/immolator/multi/update_overlays()
	. = ..()
	var/obj/item/ammo_casing/energy/shot = ammo_type[select]
	var/append = shot.select_name
	. += image(icon, icon_state = "multilensimmolator-[append]")

/obj/item/gun/energy/immolator/multi/cyborg
	name = "cyborg immolator cannon"
	ammo_type = list(/obj/item/ammo_casing/energy/immolator/scatter/cyborg, /obj/item/ammo_casing/energy/immolator/strong/cyborg) // scatter is default, because it is more useful
	attachable_allowed = GUN_MODULE_CLASS_NONE

// MARK: Laser tag
/obj/item/gun/energy/laser/tag
	icon_state = "bluetag"
	item_state = "laser"
	name = "laser tag gun"
	desc = "Standard issue weapon of the Imperial Guard"
	origin_tech = "combat=2;magnets=2"
	clumsy_check = FALSE
	needs_permit = FALSE
	ammo_x_offset = 2
	selfcharge = TRUE
	accuracy = GUN_ACCURACY_PISTOL
	weapon_weight = WEAPON_LIGHT
	attachable_allowed = GUN_MODULE_CLASS_NONE

/obj/item/gun/energy/laser/tag/blue
	ammo_type = list(/obj/item/ammo_casing/energy/laser/bluetag)

/obj/item/gun/energy/laser/tag/red
	icon_state = "redtag"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/redtag)

// MARK: Mounted
/obj/item/gun/energy/laser/mounted
	name = "mounted laser"
	desc = "An arm mounted cannon that fires lethal lasers."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "laser"
	item_state = "armcannonlase"
	selfcharge = TRUE
	trigger_guard = TRIGGER_GUARD_ALLOW_ALL
	attachable_allowed = null
