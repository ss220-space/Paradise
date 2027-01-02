/obj/structure/closet/secure_closet/captains
	name = "captain's locker"
	req_access = list(ACCESS_CAPTAIN)
	icon_state = "capsecure"

/obj/structure/closet/secure_closet/captains/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик капитана",
		GENITIVE = "шкафчика капитана",
		DATIVE = "шкафчику капитана",
		ACCUSATIVE = "шкафчик капитана",
		INSTRUMENTAL = "шкафчиком капитана",
		PREPOSITIONAL = "шкафчике капитана",
	)

/obj/structure/closet/secure_closet/captains/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/captain(src)
	else
		new /obj/item/storage/backpack/satchel_cap(src)
	new /obj/item/book/manual/faxes(src)
	new /obj/item/storage/backpack/duffel/captain(src)
	new /obj/item/cartridge/captain(src)
	new /obj/item/radio/headset/heads/captain/alt(src)
	new /obj/item/clothing/gloves/color/captain(src)
	new /obj/item/storage/belt/rapier(src)
	new /obj/item/gun/energy/gun(src)
	new /obj/item/door_remote/captain(src)
	new /obj/item/reagent_containers/cup/glass/mug/cap(src)
	new /obj/item/tank/internals/emergency_oxygen/double(src)
	new /obj/item/storage/garmentbag/captains(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/structure/closet/secure_closet/hop
	name = "head of personnel's locker"
	req_access = list(ACCESS_HOP)
	icon_state = "hop"

/obj/structure/closet/secure_closet/hop/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик главы персонала",
		GENITIVE = "шкафчика главы персонала",
		DATIVE = "шкафчику главы персонала",
		ACCUSATIVE = "шкафчик главы персонала",
		INSTRUMENTAL = "шкафчиком главы персонала",
		PREPOSITIONAL = "шкафчике главы персонала",
	)

/obj/structure/closet/secure_closet/hop/populate_contents()
	new /obj/item/clothing/glasses/hud/skills/sunglasses(src)
	new /obj/item/cartridge/hop(src)
	new /obj/item/radio/headset/heads/hop(src)
	new /obj/item/storage/box/ids(src)
	new /obj/item/storage/box/PDAs(src)
	new /obj/item/gun/energy/gun/mini(src)
	new /obj/item/flash(src)
	new /obj/item/clothing/accessory/petcollar(src)
	new /obj/item/door_remote/civillian(src)
	new /obj/item/reagent_containers/cup/glass/mug/hop(src)
	new /obj/item/clothing/accessory/medal/service(src)
	new /obj/item/storage/garmentbag/hop(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/structure/closet/secure_closet/hos
	name = "head of security's locker"
	req_access = list(ACCESS_HOS)
	icon_state = "hos"

/obj/structure/closet/secure_closet/hos/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик главы службы безопасности",
		GENITIVE = "шкафчика главы службы безопасности",
		DATIVE = "шкафчику главы службы безопасности",
		ACCUSATIVE = "шкафчик главы службы безопасности",
		INSTRUMENTAL = "шкафчиком главы службы безопасности",
		PREPOSITIONAL = "шкафчике главы службы безопасности",
	)

/obj/structure/closet/secure_closet/hos/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/security(src)
	else
		new /obj/item/storage/backpack/satchel_sec(src)
	new /obj/item/cartridge/hos(src)
	new /obj/item/radio/headset/heads/hos/alt(src)
	new /obj/item/clothing/glasses/hud/security/sunglasses(src)
	new /obj/item/clothing/gloves/combat/swat(src)
	new /obj/item/storage/lockbox/mindshield(src)
	new /obj/item/storage/box/flashbangs(src)
	new /obj/item/holosign_creator/security(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/clothing/mask/gas/sechailer/hos(src)
	new /obj/item/shield/riot/tele(src)
	new /obj/item/storage/belt/security/sec(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/gun/energy/gun/hos(src)
	new /obj/item/door_remote/head_of_security(src)
	new /obj/item/reagent_containers/cup/glass/mug/hos(src)
	new /obj/item/autoimplanter/oneuse/sec_hud(src)
	new /obj/item/clothing/accessory/medal/security(src)
	new /obj/item/clothing/glasses/hud/security/sunglasses/aviators(src)
	new /obj/item/megaphone(src)	//added here deleted on maps
	new /obj/item/reagent_containers/cup/glass/flask(src)
	new /obj/item/storage/garmentbag/hos(src)
	new /obj/item/camera_bug/security(src)

/obj/structure/closet/secure_closet/warden
	name = "warden's locker"
	req_access = list(ACCESS_ARMORY)
	icon_state = "warden"

/obj/structure/closet/secure_closet/warden/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик смотрителя",
		GENITIVE = "шкафчика смотрителя",
		DATIVE = "шкафчику смотрителя",
		ACCUSATIVE = "шкафчик смотрителя",
		INSTRUMENTAL = "шкафчиком смотрителя",
		PREPOSITIONAL = "шкафчике смотрителя",
	)

/obj/structure/closet/secure_closet/warden/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/security(src)
	else
		new /obj/item/storage/backpack/satchel_sec(src)
	new /obj/item/radio/headset/headset_sec/alt(src)
	new /obj/item/clothing/glasses/hud/security/sunglasses(src)
	new /obj/item/holosign_creator/security(src)
	new /obj/item/clothing/mask/gas/sechailer/warden(src)
	new /obj/item/storage/box/zipties(src)
	new /obj/item/storage/box/flashbangs(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/storage/belt/security/sec(src)
	new /obj/item/storage/box/holobadge(src)
	new /obj/item/clothing/gloves/color/black/krav_maga/sec(src)
	new /obj/item/megaphone(src)	//added here deleted on maps
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/storage/garmentbag/warden(src)
	new /obj/item/gun/projectile/automatic/pistol/sp8(src)
	new /obj/item/ammo_box/magazine/sp8(src)
	new /obj/item/ammo_box/magazine/sp8(src)
	new /obj/item/security_voucher(src)
	new /obj/item/security_voucher(src)
	new /obj/item/security_voucher(src)
	new /obj/item/storage/box/sec_cameras(src)
	new /obj/item/camera_bug/security(src)

/obj/structure/closet/secure_closet/pilot_sniper
	name = "sniper gun cabinet"
	req_access = list(ACCESS_PILOT)
	icon_state = "sniper"

/// Returns the six Russian case forms for the default storage name.
/obj/structure/closet/secure_closet/pilot_sniper/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для снайперской винтовки",
		GENITIVE = "шкафа для снайперской винтовки",
		DATIVE = "шкафу для снайперской винтовки",
		ACCUSATIVE = "шкаф для снайперской винтовки",
		INSTRUMENTAL = "шкафом для снайперской винтовки",
		PREPOSITIONAL = "шкафе для снайперской винтовки",
	)

/obj/structure/closet/secure_closet/pilot_sniper/populate_contents()
	new /obj/item/gun/energy/sniperrifle/pod_pilot(src)

/obj/structure/closet/secure_closet/security_grenade_launcher
	name = "security grenade launcher cabinet"
	desc = "Защищённый шкаф для хранения гранатомёта GL-06 и боеприпасов к нему. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	icon = 'icons/obj/guncabinet.dmi'
	icon_state = "guncabinet"

/obj/structure/closet/secure_closet/security_grenade_launcher/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф гранатомёта GL-06",
		GENITIVE = "шкафа гранатомёта GL-06",
		DATIVE = "шкафу гранатомёта GL-06",
		ACCUSATIVE = "шкаф гранатомёта GL-06",
		INSTRUMENTAL = "шкафом гранатомёта GL-06",
		PREPOSITIONAL = "шкафе гранатомёта GL-06",
	)

/obj/structure/closet/secure_closet/security_grenade_launcher/populate_contents()
	new /obj/item/gun/projectile/bombarda/secgl(src)
	new /obj/item/ammo_box/secgl/solid(src)
	new /obj/item/ammo_box/secgl/solid(src)
	new /obj/item/ammo_box/secgl/flash(src)
	new /obj/item/ammo_box/secgl/flash(src)
	new /obj/item/ammo_box/secgl/gas(src)
	new /obj/item/ammo_box/secgl/barricade(src)
	new /obj/item/ammo_box/secgl/paint(src)

/obj/structure/closet/secure_closet/security
	name = "security officer's locker"
	req_access = list(ACCESS_SECURITY)
	icon_state = "sec"

/obj/structure/closet/secure_closet/security/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик офицера СБ",
		GENITIVE = "шкафчика офицера СБ",
		DATIVE = "шкафчику офицера СБ",
		ACCUSATIVE = "шкафчик офицера СБ",
		INSTRUMENTAL = "шкафчиком офицера СБ",
		PREPOSITIONAL = "шкафчике офицера СБ",
	)

/obj/structure/closet/secure_closet/security/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/security(src)
	else
		new /obj/item/storage/backpack/satchel_sec(src)
	new /obj/item/clothing/suit/armor/vest/security(src)
	new /obj/item/radio/headset/headset_sec/alt(src)
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/storage/belt/security/sec(src)
	new /obj/item/holosign_creator/security(src)
	new /obj/item/clothing/mask/gas/sechailer(src)
	new /obj/item/clothing/glasses/hud/security/sunglasses(src)
	new /obj/item/clothing/head/helmet(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/clothing/suit/armor/secjacket(src)

/obj/structure/closet/secure_closet/guncabinet/wt550
	name = "security WT-550 PDW gun cabinet"
	desc = "Защищённый шкаф для хранения пистолетов-пулемётов WT-550. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/smg/wt550

/obj/structure/closet/secure_closet/guncabinet/wt550/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф пистолетов-пулемётов WT-550",
		GENITIVE = "шкафа пистолетов-пулемётов WT-550",
		DATIVE = "шкафу пистолетов-пулемётов WT-550",
		ACCUSATIVE = "шкаф пистолетов-пулемётов WT-550",
		INSTRUMENTAL = "шкафом пистолетов-пулемётов WT-550",
		PREPOSITIONAL = "шкафе пистолетов-пулемётов WT-550",
	)

/obj/structure/closet/secure_closet/guncabinet/sp91
	name = "security SP-91-RC gun cabinet"
	desc = "Защищённый шкаф для хранения пистолетов-пулемётов SP-91-RC. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/smg/sp91rc

/obj/structure/closet/secure_closet/guncabinet/sp91/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф пистолетов-пулемётов SP-91-RC",
		GENITIVE = "шкафа пистолетов-пулемётов SP-91-RC",
		DATIVE = "шкафу пистолетов-пулемётов SP-91-RC",
		ACCUSATIVE = "шкаф пистолетов-пулемётов SP-91-RC",
		INSTRUMENTAL = "шкафом пистолетов-пулемётов SP-91-RC",
		PREPOSITIONAL = "шкафе пистолетов-пулемётов SP-91-RC",
	)

/obj/structure/closet/secure_closet/guncabinet/sparkle_a12
	name = "security Sparkle-A12 gun cabinet"
	desc = "Защищённый шкаф для хранения пистолетов-пулемётов А9 \"Искра\". Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/smg/sparkle_a12

/obj/structure/closet/secure_closet/guncabinet/sparkle_a12/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф пистолетов-пулемётов А9 \"Искра\"",
		GENITIVE = "шкафа пистолетов-пулемётов А9 \"Искра\"",
		DATIVE = "шкафу пистолетов-пулемётов А9 \"Искра\"",
		ACCUSATIVE = "шкаф пистолетов-пулемётов А9 \"Искра\"",
		INSTRUMENTAL = "шкафом пистолетов-пулемётов А9 \"Искра\"",
		PREPOSITIONAL = "шкафе пистолетов-пулемётов А9 \"Искра\""
	)

/obj/structure/closet/secure_closet/guncabinet/sfg
	name = "security SFG-5 SMG gun cabinet"
	desc = "Защищённый шкаф для хранения пистолетов-пулемётов SFG-5. Внутри лежит диск с шаблоном печати магазинов."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/smg/sfg

/obj/structure/closet/secure_closet/guncabinet/sfg/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф пистолетов-пулемётов SFG-5",
		GENITIVE = "шкафа пистолетов-пулемётов SFG-5",
		DATIVE = "шкафу пистолетов-пулемётов SFG-5",
		ACCUSATIVE = "шкаф пистолетов-пулемётов SFG-5",
		INSTRUMENTAL = "шкафом пистолетов-пулемётов SFG-5",
		PREPOSITIONAL = "шкафе пистолетов-пулемётов SFG-5"
	)

/obj/structure/closet/secure_closet/guncabinet/sfg/populate_contents()
	. = ..()
	new /obj/item/disk/design_disk/security/sfg5_mag(src)

/obj/structure/closet/secure_closet/guncabinet/saber
	name = "Nanotrasen Saber SMG gun cabinet"
	desc = "Защищённый шкаф для хранения пистолетов-пулемётов Saber. Внутри лежит диск с шаблоном печати магазинов."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/smg/saber/rubber

/obj/structure/closet/secure_closet/guncabinet/saber/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф пистолетов-пулемётов Saber",
		GENITIVE = "шкафа пистолетов-пулемётов Saber",
		DATIVE = "шкафу пистолетов-пулемётов Saber",
		ACCUSATIVE = "шкаф пистолетов-пулемётов Saber",
		INSTRUMENTAL = "шкафом пистолетов-пулемётов Saber",
		PREPOSITIONAL = "шкафе пистолетов-пулемётов Saber"
	)

/obj/structure/closet/secure_closet/guncabinet/saber/populate_contents()
	. = ..()
	new /obj/item/disk/design_disk/security/saber_mag(src)

/obj/structure/closet/secure_closet/guncabinet/ak814
	name = "Soviet AK-814 gun cabinet"
	desc = "Защищённый шкаф для хранения штурмовых винтовок АК-814. В отсеке для хранения дискет заметна большая вмятина."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/ak814/weakened

/obj/structure/closet/secure_closet/guncabinet/ak814/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф штурмовой винтовки АК-814",
		GENITIVE = "шкафа штурмовой винтовки АК-814",
		DATIVE = "шкафу штурмовой винтовки АК-814",
		ACCUSATIVE = "шкаф штурмовой винтовки АК-814",
		INSTRUMENTAL = "шкафом штурмовой винтовки АК-814",
		PREPOSITIONAL = "шкафе штурмовой винтовки АК-814"
	)

/obj/structure/closet/secure_closet/guncabinet/ak814/populate_contents()
	. = ..()
	new /obj/item/disk/design_disk/security/ak814_mag(src)
	new /obj/item/disk/design_disk/security/aksu_ammo(src)

/obj/structure/closet/secure_closet/guncabinet/secspear
	name = "security telescopic energy spear cabinet"
	desc = "Защищённый шкаф для хранения энергетических копий. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/twohanded/spear/secspear

/obj/structure/closet/secure_closet/guncabinet/secspear/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф энергетических копий",
		GENITIVE = "шкафа энергетических копий",
		DATIVE = "шкафу энергетических копий",
		ACCUSATIVE = "шкаф энергетических копий",
		INSTRUMENTAL = "шкафом энергетических копий",
		PREPOSITIONAL = "шкафе энергетических копий",
	)

/obj/structure/closet/secure_closet/guncabinet/lasergun
	name = "security laser gun cabinet"
	desc = "Защищённый шкаф для хранения лазерных винтовок. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/energy/laser/hitscan/carbine

/obj/structure/closet/secure_closet/guncabinet/lasergun/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных винтовок",
		GENITIVE = "шкафа лазерных винтовок",
		DATIVE = "шкафу лазерных винтовок",
		ACCUSATIVE = "шкаф лазерных винтовок",
		INSTRUMENTAL = "шкафом лазерных винтовок",
		PREPOSITIONAL = "шкафе лазерных винтовок",
	)

/obj/structure/closet/secure_closet/guncabinet/lasergun/pistols
	name = "security laser pistols cabinet"
	desc = "Защищённый шкаф для хранения лазерных пистолетов. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/hitscan/pistol

/obj/structure/closet/secure_closet/guncabinet/lasergun/pistol/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных пистолетов",
		GENITIVE = "шкафа лазерных пистолетов",
		DATIVE = "шкафу лазерных пистолетов",
		ACCUSATIVE = "шкаф лазерных пистолетов",
		INSTRUMENTAL = "шкафом лазерных пистолетов",
		PREPOSITIONAL = "шкафе лазерных пистолетов",
	)

/obj/structure/closet/secure_closet/guncabinet/lasergun/smg
	name = "security laser smg cabinet"
	desc = "Защищённый шкаф для хранения лазерных автоматов. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/hitscan/assault_mg

/obj/structure/closet/secure_closet/guncabinet/lasergun/smg/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных автоматов",
		GENITIVE = "шкафа лазерных автоматов",
		DATIVE = "шкафу лазерных автоматов",
		ACCUSATIVE = "шкаф лазерных автоматов",
		INSTRUMENTAL = "шкафом лазерных автоматов",
		PREPOSITIONAL = "шкафе лазерных автоматов",
	)

/obj/structure/closet/secure_closet/guncabinet/lasergun/shotguns
	name = "security laser shotguns cabinet"
	desc = "Защищённый шкаф для хранения лазерных дробовиков. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/hitscan/shotgun

/obj/structure/closet/secure_closet/guncabinet/lasergun/shotguns/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных дробовиков",
		GENITIVE = "шкафа лазерных дробовиков",
		DATIVE = "шкафу лазерных дробовиков",
		ACCUSATIVE = "шкаф лазерных дробовиков",
		INSTRUMENTAL = "шкафом лазерных дробовиков",
		PREPOSITIONAL = "шкафе лазерных дробовиков",
	)

/obj/structure/closet/secure_closet/guncabinet/energygun
	name = "security energy gun cabinet"
	desc = "Защищённый шкаф для хранения энергетических карабинов. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/energy/gun

/obj/structure/closet/secure_closet/guncabinet/energygun/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф энергетических карабинов",
		GENITIVE = "шкафа энергетических карабинов",
		DATIVE = "шкафу энергетических карабинов",
		ACCUSATIVE = "шкаф энергетических карабинов",
		INSTRUMENTAL = "шкафом энергетических карабинов",
		PREPOSITIONAL = "шкафе энергетических карабинов",
	)

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine
	name = "security automatic laser gun cabinet"
	desc = "Защищённый шкаф для хранения автоматических лазерных винтовок. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/energy/laser/automatic/carbine

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф автоматических энерго-винтовок",
		GENITIVE = "шкафа автоматических энерго-винтовок",
		DATIVE = "шкафу автоматических энерго-винтовок",
		ACCUSATIVE = "шкаф автоматических энерго-винтовок",
		INSTRUMENTAL = "шкафом автоматических энерго-винтовок",
		PREPOSITIONAL = "шкафе автоматических энерго-винтовок",
	)


/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/pistols
	name = "security automatic laser pistol cabinet"
	desc = "Защищённый шкаф для хранения автоматических лазерных пистолетов. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/automatic/pistol

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/pistols/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф автоматических энергопистолетов",
		GENITIVE = "шкафа автоматических энергопистолетов",
		DATIVE = "шкафу автоматических энергопистолетов",
		ACCUSATIVE = "шкаф автоматических энергопистолетов",
		INSTRUMENTAL = "шкафом автоматических энергопистолетов",
		PREPOSITIONAL = "шкафе автоматических энергопистолетов",
	)

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/smg
	name = "security automatic laser smg cabinet"
	desc = "Защищённый шкаф для хранения автоматических лазерных автоматов. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/automatic/assault_mg

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/smg/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф автоматических энерго-автоматов",
		GENITIVE = "шкафа автоматических энерго-автоматов",
		DATIVE = "шкафу автоматических энерго-автоматов",
		ACCUSATIVE = "шкаф автоматических энерго-автоматов",
		INSTRUMENTAL = "шкафом автоматических энерго-автоматов",
		PREPOSITIONAL = "шкафе автоматических энерго-автоматов",
	)

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/shotguns
	name = "security automatic laser shotgun cabinet"
	desc = "Защищённый шкаф для хранения автоматических лазерных дробовикоы. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/laser/automatic/shotgun

/obj/structure/closet/secure_closet/guncabinet/automatic_carbine/shotguns/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф автоматических энерго-дробовиков",
		GENITIVE = "шкафа автоматических энерго-дробовиков",
		DATIVE = "шкафу автоматических энерго-дробовиков",
		ACCUSATIVE = "шкаф автоматических энерго-дробовиков",
		INSTRUMENTAL = "шкафом автоматических энерго-дробовиков",
		PREPOSITIONAL = "шкафе автоматических энерго-дробовиков",
	)

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun
	name = "security accumulator-energy gun cabinet"
	desc = "Защищённый шкаф для хранения лазерных винтовок, работающих на аккумуляторах. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/energy/accumulator/energy_carbine

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф аккумуляторных энерго-винтовок",
		GENITIVE = "шкафа аккумуляторных энерго-винтовок",
		DATIVE = "шкафу аккумуляторных энерго-винтовок",
		ACCUSATIVE = "шкаф аккумуляторных энерго-винтовок",
		INSTRUMENTAL = "шкафом аккумуляторных энерго-винтовок",
		PREPOSITIONAL = "шкафе аккумуляторных энерго-винтовок",
	)

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/pistols
	name = "security accumulator-energy pistols cabinet"
	desc = "Защищённый шкаф для хранения лазерных пистолетов, работающих на аккумуляторах. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/accumulator/energy_pistol

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/pistols/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф аккумуляторных энергопистолетов",
		GENITIVE = "шкафа аккумуляторных энергопистолетов",
		DATIVE = "шкафу аккумуляторных энергопистолетов",
		ACCUSATIVE = "шкаф аккумуляторных энергопистолетов",
		INSTRUMENTAL = "шкафом аккумуляторных энергопистолетов",
		PREPOSITIONAL = "шкафе аккумуляторных энергопистолетов",
	)

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/smg
	name = "security accumulator-energy smg cabinet"
	desc = "Защищённый шкаф для хранения лазерных автоматов, работающих на аккумуляторах. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/accumulator/automatic

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/smg/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф аккумуляторных энерго-автоматов",
		GENITIVE = "шкафа аккумуляторных энерго-автоматов",
		DATIVE = "шкафу аккумуляторных энерго-автоматов",
		ACCUSATIVE = "шкаф аккумуляторных энерго-автоматов",
		INSTRUMENTAL = "шкафом аккумуляторных энерго-автоматов",
		PREPOSITIONAL = "шкафе аккумуляторных энерго-автоматов",
	)

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/shotguns
	name = "security accumulator-energy shotguns cabinet"
	desc = "Защищённый шкаф для хранения лазерных дробовиков, работающих на аккумуляторах. Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/accumulator/shotgun

/obj/structure/closet/secure_closet/guncabinet/accumulator_gun/shotguns/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф аккумуляторных энерго-дробовиков",
		GENITIVE = "шкафа аккумуляторных энерго-дробовиков",
		DATIVE = "шкафу аккумуляторных энерго-дробовиков",
		ACCUSATIVE = "шкаф аккумуляторных энерго-дробовиков",
		INSTRUMENTAL = "шкафом аккумуляторных энерго-дробовиков",
		PREPOSITIONAL = "шкафе аккумуляторных энерго-дробовиков",
	)

/obj/structure/closet/secure_closet/guncabinet/lr30
	name = "security LR-30 gun cabinet"
	desc = "Защищённый шкаф для хранения лазерных винтовок LR-30. Шкаф прикручен к полу."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/lr30

/obj/structure/closet/secure_closet/guncabinet/lr30/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных винтовок LR-30",
		GENITIVE = "шкафа лазерных винтовок LR-30",
		DATIVE = "шкафу лазерных винтовок LR-30",
		ACCUSATIVE = "шкаф лазерных винтовок LR-30",
		INSTRUMENTAL = "шкафом лазерных винтовок LR-30",
		PREPOSITIONAL = "шкафе лазерных винтовок LR-30",
	)

/obj/structure/closet/secure_closet/guncabinet/lasercarbine
	name = "security IK-60 gun cabinet"
	desc = "Защищённый шкаф для хранения лазерных карабинов IK-60. Внутри хранится диск для печати магазинов и боеприпасов."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/automatic/ik60

/obj/structure/closet/secure_closet/guncabinet/lasercarbine/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф лазерных карабинов IK-60",
		GENITIVE = "шкафа лазерных карабинов IK-60",
		DATIVE = "шкафу лазерных карабинов IK-60",
		ACCUSATIVE = "шкаф лазерных карабинов IK-60",
		INSTRUMENTAL = "шкафом лазерных карабинов IK-60",
		PREPOSITIONAL = "шкафе лазерных карабинов IK-60",
	)

/obj/structure/closet/secure_closet/guncabinet/lasercarbine/populate_contents()
	. = ..()
	new /obj/item/disk/design_disk/security/laser_carbine_mag(src)

/obj/structure/closet/secure_closet/guncabinet/plasma_pistols
	name = "plasma pistol gun cabinet"
	desc = "Защищённый шкаф для хранения плазменных пистолетов модели \"Щитобой\". Шкаф прикручен к полу."
	stored_weapon = /obj/item/gun/energy/plasma_pistol

/obj/structure/closet/secure_closet/guncabinet/plasma_pistols/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф плазменных пистолетов",
		GENITIVE = "шкафа плазменных пистолетов",
		DATIVE = "шкафу плазменных пистолетов",
		ACCUSATIVE = "шкаф плазменных пистолетов",
		INSTRUMENTAL = "шкафом плазменных пистолетов",
		PREPOSITIONAL = "шкафе плазменных пистолетов",
	)

/obj/item/disk/design_disk/security
	name = "security design disk"
	desc = "Дискета, на которой находится шаблон печати оружейной технологии, недоступной для получения обычными способами."
	icon_state = "holodisk"
	var/design_type

/obj/item/disk/design_disk/security/Initialize(mapload)
	. = ..()
	if(isnull(design_type))
		return INITIALIZE_HINT_QDEL

	blueprint = new design_type()

/obj/item/disk/design_disk/security/sfg5_mag
	name = "SFG-5 SMG magazine design"
	desc = "Дискета, на которой находится шаблон печати магазинов для ПП SFG-5."
	design_type = /datum/design/sfg9mm

/obj/item/disk/design_disk/security/sfg5_mag/get_ru_names()
	return alist(
		NOMINATIVE = "дискета шаблона печати магазина для SFG-5",
		GENITIVE = "дискеты шаблона печати магазина для SFG-5",
		DATIVE = "дискете шаблона печати магазина для SFG-5",
		ACCUSATIVE = "дискету шаблона печати магазина для SFG-5",
		INSTRUMENTAL = "дискетой шаблона печати магазина для SFG-5",
		PREPOSITIONAL = "дискете шаблона печати магазина для SFG-5"
	)

/obj/item/disk/design_disk/security/saber_mag
	name = "Saber SMG magazine design"
	desc = "Дискета, на которой находится шаблон печати магазинов для ПП Saber"
	design_type = /datum/design/smgm9mm

/obj/item/disk/design_disk/security/saber_mag/get_ru_names()
	return alist(
		NOMINATIVE = "дискета шаблона печати магазина для Saber",
		GENITIVE = "дискеты шаблона печати магазина для Saber",
		DATIVE = "дискете шаблона печати магазина для Saber",
		ACCUSATIVE = "дискету шаблона печати магазина для Saber",
		INSTRUMENTAL = "дискетой шаблона печати магазина для Saber",
		PREPOSITIONAL = "дискете шаблона печати магазина для Saber"
	)

/obj/item/disk/design_disk/security/ak814_mag
	name = "AK-814 magazine design"
	desc = "Дискета, на которой находится шаблон печати магазинов для штурмовой винтовки АК-814"
	design_type = /datum/design/ak814_mag

/obj/item/disk/design_disk/security/ak814_mag/get_ru_names()
	return alist(
		NOMINATIVE = "дискета шаблона печати магазина для АК-814",
		GENITIVE = "дискеты шаблона печати магазина для АК-814",
		DATIVE = "дискете шаблона печати магазина для АК-814",
		ACCUSATIVE = "дискету шаблона печати магазина для АК-814",
		INSTRUMENTAL = "дискетой шаблона печати магазина для АК-814",
		PREPOSITIONAL = "дискете шаблона печати магазина для АК-814"
	)

/obj/item/disk/design_disk/security/aksu_ammo
	name = "AK-814 ammo box design"
	desc = "Дискета, на которой находится шаблон печати патронов для штурмовой винтовки АК-814. Судя по всему, диск повреждён."
	design_type = /datum/design/aksu_ammo_box

/obj/item/disk/design_disk/security/aksu_ammo/get_ru_names()
	return alist(
		NOMINATIVE = "дискета шаблона печати патронов для АК-814",
		GENITIVE = "дискеты шаблона печати патронов для АК-814",
		DATIVE = "дискете шаблона печати патронов для АК-814",
		ACCUSATIVE = "дискету шаблона печати патронов для АК-814",
		INSTRUMENTAL = "дискетой шаблона печати патронов для АК-814",
		PREPOSITIONAL = "дискете шаблона печати патронов для АК-814"
	)

/obj/item/disk/design_disk/security/laser_carbine_mag
	name = "IK-60 magazine design"
	desc = "Дискета, на которой находится шаблон печати магазинов для лазерного карабина IK-60."
	design_type = /datum/design/laser_carbine_mag

/obj/item/disk/design_disk/security/laser_carbine_mag/get_ru_names()
	return alist(
		NOMINATIVE = "дискета шаблона печати магазина для IK-60",
		GENITIVE = "дискеты шаблона печати магазина для IK-60",
		DATIVE = "дискете шаблона печати магазина для IK-60",
		ACCUSATIVE = "дискету шаблона печати магазина для IK-60",
		INSTRUMENTAL = "дискетой шаблона печати магазина для IK-60",
		PREPOSITIONAL = "дискете шаблона печати магазина для IK-60"
	)


/obj/structure/closet/secure_closet/guncabinet/riot_shotgun
	name = "security riot shotgun cabinet"
	desc = "Защищённый шкаф для хранения помповых дробовиков."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/shotgun/riot

/obj/structure/closet/secure_closet/guncabinet/riot_shotgun/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф помповых дробовиков",
		GENITIVE = "шкафа помповых дробовиков",
		DATIVE = "шкафу помповых дробовиков",
		ACCUSATIVE = "шкаф помповых дробовиков",
		INSTRUMENTAL = "шкафом помповых дробовиков",
		PREPOSITIONAL = "шкафе помповых дробовиков",
	)

/obj/structure/closet/secure_closet/guncabinet/winchester
	name = "security lever action shotgun cabinet"
	desc = "Защищённый шкаф для хранения рычажных дробовиков."
	req_access = list(ACCESS_ARMORY)
	stored_weapon = /obj/item/gun/projectile/shotgun/winchester

/obj/structure/closet/secure_closet/guncabinet/winchester/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф рычажных дробовиков",
		GENITIVE = "шкафа рычажных дробовиков",
		DATIVE = "шкафу рычажных дробовиков",
		ACCUSATIVE = "шкаф рычажных дробовиков",
		INSTRUMENTAL = "шкафом рычажных дробовиков",
		PREPOSITIONAL = "шкафе рычажных дробовиков",
	)


/obj/structure/closet/secure_closet/brigdoc
	name = "brig physician's locker"
	req_access = list(ACCESS_BRIG)
	icon_state = "brigmed"

/obj/structure/closet/secure_closet/brigdoc/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик бриг-медика",
		GENITIVE = "шкафчика бриг-медика",
		DATIVE = "шкафчику бриг-медика",
		ACCUSATIVE = "шкафчик бриг-медика",
		INSTRUMENTAL = "шкафчиком бриг-медика",
		PREPOSITIONAL = "шкафчике бриг-медика",
	)

/obj/structure/closet/secure_closet/brigdoc/populate_contents()
	new /obj/item/storage/backpack/duffel/medical(src)
	if(prob(50))
		new /obj/item/storage/backpack/medic(src)
	else
		new /obj/item/storage/backpack/satchel_med(src)
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/flash(src)
	new /obj/item/storage/belt/medical(src)
	new /obj/item/storage/belt/medical/surgery/loaded(src)
	new /obj/item/handheld_defibrillator/(src)
	new /obj/item/handheld_defibrillator/(src)
	new /obj/item/reagent_containers/hypospray/safety(src)
	new /obj/item/reagent_containers/hypospray/safety(src)
	new /obj/item/sensor_device/advanced/security(src)
	new /obj/item/radio/headset/headset_brigphys(src)
	new /obj/item/storage/garmentbag/brigdoc(src)
	new /obj/item/storage/box/autoinjectors(src)
	new /obj/item/storage/firstaid/premium(src)
	new /obj/item/implantcase(src)

/obj/structure/closet/secure_closet/blueshield
	name = "blueshield's locker"
	req_access = list(ACCESS_BLUESHIELD)
	icon_state = "bssecure"

/obj/structure/closet/secure_closet/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик офицера \"Синий Щит\"",
		GENITIVE = "шкафчика офицера \"Синий Щит\"",
		DATIVE = "шкафчику офицера \"Синий Щит\"",
		ACCUSATIVE = "шкафчик офицера \"Синий Щит\"",
		INSTRUMENTAL = "шкафчиком офицера \"Синий Щит\"",
		PREPOSITIONAL = "шкафчике офицера \"Синий Щит\"",
	)

/obj/structure/closet/secure_closet/blueshield/populate_contents()
	new /obj/item/storage/briefcase(src)
	new	/obj/item/storage/firstaid/adv(src)
	new /obj/item/pinpointer/crew(src)
	new /obj/item/storage/belt/security/sec(src)
	new /obj/item/clothing/gloves/combat/swat(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/clothing/mask/gas/sechailer/blue(src)
	new /obj/item/clothing/mask/gas/sechailer(src)
	new /obj/item/sensor_device/advanced/command(src)
	new /obj/item/storage/garmentbag/blueshield(src)
	new /obj/item/storage/belt/security/webbing(src)
	new /obj/item/reagent_containers/spray/cleaner/tactical(src)

/obj/structure/closet/secure_closet/ntrep
	name = "Nanotrasen Representative's locker"
	req_access = list(ACCESS_NTREP)
	icon_state = "nt"

/obj/structure/closet/secure_closet/ntrep/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик представителя \"Нанотрейзен\"",
		GENITIVE = "шкафчика представителя \"Нанотрейзен\"",
		DATIVE = "шкафчику представителя \"Нанотрейзен\"",
		ACCUSATIVE = "шкафчик представителя \"Нанотрейзен\"",
		INSTRUMENTAL = "шкафчиком представителя \"Нанотрейзен\"",
		PREPOSITIONAL = "шкафчике представителя \"Нанотрейзен\"",
	)

/obj/structure/closet/secure_closet/ntrep/populate_contents()
	new /obj/item/book/manual/faxes(src)
	new /obj/item/storage/briefcase(src)
	new /obj/item/paicard(src)
	new /obj/item/flash(src)
	new /obj/item/clothing/glasses/hud/skills/sunglasses(src)
	new /obj/item/storage/box/tapes(src)
	new /obj/item/taperecorder(src)
	new /obj/item/storage/garmentbag/ntrep(src)

/obj/structure/closet/secure_closet/security/cargo

/obj/structure/closet/secure_closet/security/cargo/populate_contents()
	new /obj/item/clothing/accessory/armband/cargo(src)
	new /obj/item/encryptionkey/headset_cargo(src)

/obj/structure/closet/secure_closet/security/engine

/obj/structure/closet/secure_closet/security/engine/populate_contents()
	new /obj/item/clothing/accessory/armband/engine(src)
	new /obj/item/encryptionkey/headset_eng(src)

/obj/structure/closet/secure_closet/security/science

/obj/structure/closet/secure_closet/security/science/populate_contents()
	new /obj/item/clothing/accessory/armband/science(src)
	new /obj/item/encryptionkey/headset_sci(src)

/obj/structure/closet/secure_closet/security/med

/obj/structure/closet/secure_closet/security/med/populate_contents()
	new /obj/item/clothing/accessory/armband/medgreen(src)
	new /obj/item/encryptionkey/headset_med(src)

/obj/structure/closet/secure_closet/cabinet/detective
	name = "detective's cabinet"
	icon_state = "cabinetdetective"
	req_access = list(ACCESS_FORENSICS_LOCKERS)

/obj/structure/closet/secure_closet/cabinet/detective/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф детектива",
		GENITIVE = "шкафа детектива",
		DATIVE = "шкафу детектива",
		ACCUSATIVE = "шкаф детектива",
		INSTRUMENTAL = "шкафом детектива",
		PREPOSITIONAL = "шкафе детектива",
	)

/obj/structure/closet/secure_closet/cabinet/detective/populate_contents()
	new /obj/item/storage/backpack/satchel_detective(src)
	new /obj/item/storage/backpack/detective(src)
	new /obj/item/storage/backpack/duffel/detective(src)
	new /obj/item/clothing/gloves/color/black/forensics(src)
	new /obj/item/radio/headset/headset_sec/alt(src)
	new /obj/item/detective_scanner(src)
	new /obj/item/clothing/glasses/sunglasses/yeah(src)
	new /obj/item/storage/belt/security/detective(src)
	new /obj/item/clothing/accessory/holobadge/detective(src)
	new /obj/item/storage/garmentbag/detective(src)

/obj/structure/closet/secure_closet/injection
	name = "lethal injections locker"
	req_access = list(ACCESS_SECURITY)

/// Returns the six Russian case forms for the default storage name.
/obj/structure/closet/secure_closet/injection/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для летальных инъекций",
		GENITIVE = "шкафчика для летальных инъекций",
		DATIVE = "шкафчику для летальных инъекций",
		ACCUSATIVE = "шкафчик для летальных инъекций",
		INSTRUMENTAL = "шкафчиком для летальных инъекций",
		PREPOSITIONAL = "шкафчике для летальных инъекций",
	)

/obj/structure/closet/secure_closet/injection/populate_contents()
	new /obj/item/reagent_containers/syringe/lethal(src)
	new /obj/item/reagent_containers/syringe/lethal(src)

/obj/structure/closet/secure_closet/brig
	name = "brig locker"
	req_access = list(ACCESS_BRIG)
	anchored = TRUE
	var/id = null

/obj/structure/closet/secure_closet/brig/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик брига",
		GENITIVE = "шкафчика брига",
		DATIVE = "шкафчику брига",
		ACCUSATIVE = "шкафчик брига",
		INSTRUMENTAL = "шкафчиком брига",
		PREPOSITIONAL = "шкафчике брига",
	)

/obj/structure/closet/secure_closet/brig/populate_contents()
	new /obj/item/clothing/under/prison(src)
	new /obj/item/clothing/head/prison(src)
	new /obj/item/clothing/shoes/prison(src)
	new /obj/item/card/id/prisoner/random(src)
	new /obj/item/radio/headset/prisoner(src)

/obj/structure/closet/secure_closet/brig/evidence
	name = "evidence locker"
	req_access = list(ACCESS_SECURITY)

/obj/structure/closet/secure_closet/brig/evidence/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для улик",
		GENITIVE = "шкафчика для улик",
		DATIVE = "шкафчику для улик",
		ACCUSATIVE = "шкафчик для улик",
		INSTRUMENTAL = "шкафчиком для улик",
		PREPOSITIONAL = "шкафчике для улик",
	)

/obj/structure/closet/secure_closet/brig/evidence/populate_contents()
	new /obj/item/stack/sheet/cardboard(src)

/obj/structure/closet/secure_closet/courtroom
	name = "courtroom locker"
	req_access = list(ACCESS_COURT)

/obj/structure/closet/secure_closet/courtroom/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик зала суда",
		GENITIVE = "шкафчика зала суда",
		DATIVE = "шкафчику зала суда",
		ACCUSATIVE = "шкафчик зала суда",
		INSTRUMENTAL = "шкафчиком зала суда",
		PREPOSITIONAL = "шкафчике зала суда",
	)

/obj/structure/closet/secure_closet/courtroom/populate_contents()
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/paper/Court (src)
	new /obj/item/paper/Court (src)
	new /obj/item/paper/Court (src)
	new /obj/item/pen (src)
	new /obj/item/clothing/suit/judgerobe (src)
	new /obj/item/clothing/head/powdered_wig (src)
	new /obj/item/storage/briefcase(src)

/obj/structure/closet/secure_closet/magistrate
	name = "Magistrate's locker"
	req_access = list(ACCESS_MAGISTRATE)
	icon_state = "magistrate"

/obj/structure/closet/secure_closet/magistrate/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик магистрата",
		GENITIVE = "шкафчика магистрата",
		DATIVE = "шкафчику магистрата",
		ACCUSATIVE = "шкафчик магистрата",
		INSTRUMENTAL = "шкафчиком магистрата",
		PREPOSITIONAL = "шкафчике магистрата",
	)

/obj/structure/closet/secure_closet/magistrate/populate_contents()
	new /obj/item/book/manual/faxes(src)
	new /obj/item/storage/secure/briefcase(src)
	new /obj/item/flash(src)
	new /obj/item/clothing/glasses/sunglasses(src)
	new /obj/item/gavelblock(src)
	new /obj/item/gavelhammer(src)
	new /obj/item/clothing/accessory/medal/legal(src)
	new /obj/item/clothing/accessory/head_strip/lawyers_badge(src)
	new /obj/item/radio/headset/heads/magistrate/alt(src)	//added here deleted on maps
	new /obj/item/megaphone(src)
	new /obj/item/storage/garmentbag/magistrate(src)
	new /obj/item/storage/box/tapes(src)
