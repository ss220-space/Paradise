/obj/structure/closet/secure_closet/engineering_chief
	name = "chief engineer's locker"
	req_access = list(ACCESS_CE)
	icon_state = "ce"

/obj/structure/closet/secure_closet/engineering_chief/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик главного инженера",
		GENITIVE = "шкафчика главного инженера",
		DATIVE = "шкафчику главного инженера",
		ACCUSATIVE = "шкафчик главного инженера",
		INSTRUMENTAL = "шкафчиком главного инженера",
		PREPOSITIONAL = "шкафчике главного инженера",
	)

/obj/structure/closet/secure_closet/engineering_chief/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/industrial(src)
	else
		new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/duffel/engineering(src)
	new /obj/item/areaeditor/blueprints/ce(src)
	new /obj/item/storage/box/permits(src)
	new /obj/item/clothing/glasses/welding/superior(src)
	new /obj/item/tank/jetpack/suit(src)
	new /obj/item/cartridge/ce(src)
	new /obj/item/radio/headset/heads/ce(src)
	new /obj/item/storage/toolbox/mechanical(src)
	new /obj/item/clothing/mask/gas(src)
	new /obj/item/multitool(src)
	new /obj/item/holosign_creator/engineering(src)
	new /obj/item/flash(src)
	new /obj/item/door_remote/chief_engineer(src)
	new /obj/item/rpd(src)
	new /obj/item/reagent_containers/cup/glass/mug/ce(src)
	new /obj/item/autoimplanter/oneuse/meson_eyes(src)
	new /obj/item/clothing/glasses/meson/atmos(src)
	new /obj/item/clothing/accessory/medal/engineering(src)
	new /obj/item/holosign_creator/atmos(src)
	new /obj/item/megaphone(src)
	new /obj/item/storage/garmentbag/engineering_chief(src)
	new /obj/item/storage/bag/construction(src)
	new /obj/item/storage/belt/utility/chief/full(src)
	new /obj/item/gun/energy/gun/mini(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/structure/closet/secure_closet/engineering_electrical
	name = "electrical supplies locker"
	req_access = list(ACCESS_ENGINE_EQUIP)
	icon_state = "toolcloset"
	custom_door_overlay = "engelec"

/obj/structure/closet/secure_closet/engineering_electrical/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик с электрооборудованием",
		GENITIVE = "шкафчика с электрооборудованием",
		DATIVE = "шкафчику с электрооборудованием",
		ACCUSATIVE = "шкафчик с электрооборудованием",
		INSTRUMENTAL = "шкафчиком с электрооборудованием",
		PREPOSITIONAL = "шкафчике с электрооборудованием",
	)

/obj/structure/closet/secure_closet/engineering_electrical/populate_contents()
	new /obj/item/storage/toolbox/electrical(src)
	new /obj/item/storage/toolbox/electrical(src)
	new /obj/item/storage/toolbox/electrical(src)
	new /obj/item/apc_electronics(src)
	new /obj/item/apc_electronics(src)
	new /obj/item/apc_electronics(src)
	new /obj/item/multitool(src)
	new /obj/item/multitool(src)
	new /obj/item/multitool(src)
	new /obj/item/clothing/head/beret/eng

/obj/structure/closet/secure_closet/engineering_welding
	name = "welding supplies locker"
	req_access = list(ACCESS_ENGINE_EQUIP)
	icon_state = "toolcloset"
	custom_door_overlay = "engweld"

/obj/structure/closet/secure_closet/engineering_welding/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик со сварочным оборудованием",
		GENITIVE = "шкафчика со сварочным оборудованием",
		DATIVE = "шкафчику со сварочным оборудованием",
		ACCUSATIVE = "шкафчик со сварочным оборудованием",
		INSTRUMENTAL = "шкафчиком со сварочным оборудованием",
		PREPOSITIONAL = "шкафчике со сварочным оборудованием",
	)

/obj/structure/closet/secure_closet/engineering_welding/populate_contents()
	new /obj/item/clothing/head/welding(src)
	new /obj/item/clothing/head/welding(src)
	new /obj/item/clothing/head/welding(src)
	new /obj/item/weldingtool/largetank(src)
	new /obj/item/weldingtool/largetank(src)
	new /obj/item/weldingtool/largetank(src)

/obj/structure/closet/secure_closet/engineering_personal
	name = "engineer's locker"
	req_access = list(ACCESS_ENGINE_EQUIP)
	icon_state = "toolcloset"

/obj/structure/closet/secure_closet/engineering_personal/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик инженера",
		GENITIVE = "шкафчика инженера",
		DATIVE = "шкафчику инженера",
		ACCUSATIVE = "шкафчик инженера",
		INSTRUMENTAL = "шкафчиком инженера",
		PREPOSITIONAL = "шкафчике инженера",
	)

/obj/structure/closet/secure_closet/engineering_personal/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/industrial(src)
	else
		new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/duffel/engineering(src)
	new /obj/item/storage/toolbox/mechanical(src)
	new /obj/item/holosign_creator/engineering(src)
	new /obj/item/radio/headset/headset_eng(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/mask/gas(src)
	new /obj/item/clothing/glasses/meson(src)
	new /obj/item/clothing/gloves/color/fyellow(src)
	new /obj/item/cartridge/engineering(src)
	new /obj/item/clothing/head/beret/eng(src)
	new /obj/item/clothing/head/hardhat/orange(src)
	new /obj/item/storage/bag/construction(src)
	new /obj/item/storage/bag/construction(src)

/obj/structure/closet/secure_closet/atmos_personal
	name = "technician's locker"
	req_access = list(ACCESS_ATMOSPHERICS)
	icon_state = "atm"

/obj/structure/closet/secure_closet/atmos_personal/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик атмосферного специалиста",
		GENITIVE = "шкафчика атмосферного специалиста",
		DATIVE = "шкафчику атмосферного специалиста",
		ACCUSATIVE = "шкафчик атмосферного специалиста",
		INSTRUMENTAL = "шкафчиком атмосферного специалиста",
		PREPOSITIONAL = "шкафчике атмосферного специалиста",
	)

/obj/structure/closet/secure_closet/atmos_personal/populate_contents()
	new /obj/item/radio/headset/headset_eng(src)
	new /obj/item/clothing/glasses/meson/atmos(src)
	new /obj/item/cartridge/atmos(src)
	new /obj/item/storage/toolbox/mechanical(src)
	if(prob(50))
		new /obj/item/storage/backpack/industrial(src)
	else
		new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/duffel/atmos(src)
	new /obj/item/extinguisher(src)
	new /obj/item/grenade/gas/oxygen(src)
	new /obj/item/grenade/gas/oxygen(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/mask/gas(src)
	new /obj/item/tank/internals/emergency_oxygen/engi(src)
	new /obj/item/holosign_creator/atmos(src)
	new /obj/item/watertank/atmos(src)
	new /obj/item/clothing/suit/fire/atmos(src)
	new /obj/item/clothing/head/hardhat/atmos(src)
	new /obj/item/rpd(src)
	new /obj/item/destTagger(src)
