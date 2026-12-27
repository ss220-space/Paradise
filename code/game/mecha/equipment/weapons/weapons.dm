/obj/item/mecha_parts/mecha_equipment/weapon
	name = "mecha weapon"
	range = MECHA_RANGED
	origin_tech = "materials=3;combat=3"
	abstract_type = /obj/item/mecha_parts/mecha_equipment/weapon
	module_type = MECH_EQUIPMENT_COMBAT
	max_multiple_count = 2
	var/pb_knockback = 0
	var/projectile
	var/fire_sound
	var/projectiles_per_shot = 1
	var/variance = 0
	var/randomspread = FALSE //use random spread for machineguns, instead of shotgun scatter
	var/projectile_delay = 0
	var/projectiles
	var/projectile_energy_cost

/obj/item/mecha_parts/mecha_equipment/weapon/proc/get_shot_amount()
	return projectiles_per_shot

/obj/item/mecha_parts/mecha_equipment/weapon/get_destroy_sound()
	return chassis.weapdestrsound

/obj/item/mecha_parts/mecha_equipment/weapon/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE

	var/turf/curloc = get_turf(chassis)
	var/turf/targloc = get_turf(target)
	if(!targloc || !istype(targloc) || !curloc)
		return FALSE
	if(targloc == curloc)
		return FALSE

	for(var/i in 1 to get_shot_amount())
		spawn((i - 1) * projectile_delay)
			var/obj/projectile/A = new projectile(curloc)
			A.firer = chassis.occupant
			A.firer_source_atom = src
			A.original = target
			A.current = curloc

			var/spread = 0
			if(variance)
				if(randomspread)
					spread = round((rand() - 0.5) * variance)
				else
					spread = round((i / projectiles_per_shot - 0.5) * variance)
			A.preparePixelProjectile(target, chassis.occupant, modifiers, spread)

			chassis.use_power(energy_drain)
			projectiles--
			A.fire()
			playsound(chassis, fire_sound, 50, TRUE)

	if(isliving(target))
		if((get_dist(chassis, target) == 1) && pb_knockback)
			var/mob/living/living_target = target
			if(!(living_target.move_resist > MOVE_FORCE_NORMAL))
				var/atom/throw_target = get_edge_target_turf(living_target, chassis.dir)
				living_target.throw_at(throw_target, pb_knockback, 2)

	add_attack_logs(chassis.occupant, target, "fired a [src]")
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/energy
	name = "General Energy Weapon"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser
	equip_cooldown = 0.4 SECONDS
	name = "CH-PS \"Firedart\" Laser"
	gender = MALE
	icon_state = "mecha_firedart"
	origin_tech = "magnets=3;combat=3;engineering=3"
	energy_drain = 40
	projectile = /obj/projectile/beam
	fire_sound = 'sound/weapons/gunshots/1laser4.ogg'
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/disabler
	name = "CH-PD Disabler"
	icon_state = "mecha_disabler"
	origin_tech = "combat=3"
	projectile = /obj/projectile/beam/disabler
	fire_sound = 'sound/weapons/plasma_cutter.ogg'
	projectiles_per_shot = 2
	projectile_delay = 1
	harmful = FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy
	equip_cooldown = 1 SECONDS
	name = "CH-LC \"Solaris\" Laser Cannon"
	gender = FEMALE
	icon_state = "mecha_solaris"
	origin_tech = "magnets=4;combat=4;engineering=3"
	energy_drain = 60
	projectile = /obj/projectile/beam/laser/heavylaser
	fire_sound = 'sound/weapons/gunshots/1pulse.ogg'

/obj/item/mecha_parts/mecha_equipment/weapon/energy/ion
	equip_cooldown = 1.5  SECONDS
	name = "mkIV Ion Heavy Cannon"
	gender = FEMALE
	icon_state = "mecha_ion"
	origin_tech = "materials=4;combat=5;magnets=4"
	energy_drain = 120
	projectile = /obj/projectile/ion
	fire_sound = 'sound/weapons/ionrifle.ogg'

/obj/item/mecha_parts/mecha_equipment/weapon/energy/ionshotgun
	equip_cooldown = 1.5 SECONDS
	name = "G.M. Ion Shotgun"
	desc = "Having carefully studied the ion rifle, the brightest minds of the Gorlex Marauders found duct tape and stuck two more barrels! Impressive, isn't it?"
	icon_state = "mecha_ion"
	origin_tech = "materials=4;combat=5;magnets=4"
	energy_drain = 40
	projectile = /obj/projectile/ion/weak
	fire_sound = 'sound/weapons/ionrifle.ogg'
	projectiles_per_shot = 3
	variance = 15

/obj/item/mecha_parts/mecha_equipment/weapon/energy/tesla
	equip_cooldown = 3.5 SECONDS
	name = "P-X Tesla Cannon"
	gender = FEMALE
	desc = "Оружие для боевых экзоскелетов. Выпускает электрические разряды, подобные разрядам экспериментального двигателя Теслы."
	icon_state = "mecha_teslacannon"
	origin_tech = "materials=4;engineering=4;combat=6;magnets=6"
	energy_drain = 500
	projectile = /obj/projectile/energy/tesla/cannon
	fire_sound = 'sound/magic/lightningbolt.ogg'
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/xray
	equip_cooldown = 1 SECONDS
	name = "S-1 X-Ray Projector"
	gender = MALE
	desc = "Оружие для боевых экзоскелетов. Испускает рентгеновские лучи, проходящие через твёрдую материю."
	icon_state = "mecha_xray"
	origin_tech = "combat=6;materials=4;programming=6"
	energy_drain = 120
	projectile = /obj/projectile/beam/xray
	fire_sound = 'sound/weapons/gunshots/1xray.ogg'
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/xray/triple
	name = "X-XR Triple-barrel X-Ray Stream Projector"
	projectiles_per_shot = 3
	projectile_delay = 1

/obj/item/mecha_parts/mecha_equipment/weapon/energy/immolator
	equip_cooldown = 1.2 SECONDS
	name = "ZFI Immolation Beam Gun"
	gender = MALE
	desc = "Оружие для боевых экзоскелетов. Испускает лучи сверхвысокой температуры, воспламеняющие цели."
	icon_state = "mecha_immolator"
	origin_tech = "materials=4;engineering=4;combat=6;magnets=6"
	energy_drain = 80
	variance = 25
	projectiles_per_shot = 4
	projectile = /obj/projectile/beam/immolator/mech
	fire_sound = 'sound/weapons/gunshots/1xray.ogg'
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/pulse
	equip_cooldown = 3 SECONDS
	name = "eZ-13 mk2 Heavy pulse rifle"
	icon_state = "mecha_pulse"
	energy_drain = 120
	origin_tech = "materials=3;combat=6;powerstorage=4"
	projectile = /obj/projectile/beam/pulse/hitscan/heavy
	fire_sound = 'sound/weapons/gunshots/1pulse.ogg'
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/taser
	name = "PBT \"Pacifier\" Mounted Taser"
	gender = MALE
	icon_state = "mecha_taser"
	origin_tech = "combat=3"
	energy_drain = 20
	equip_cooldown = 0.8 SECONDS
	projectile = /obj/projectile/energy/electrode
	fire_sound = 'sound/weapons/gunshots/1taser.ogg'

/obj/item/mecha_parts/mecha_equipment/weapon/honker
	name = "HoNkER BlAsT 5000"
	icon_state = "mecha_honker"
	module_type = MECH_EQUIPMENT_CLOWN
	energy_drain = 200
	equip_cooldown = 15 SECONDS
	range = MECHA_MELEE | MECHA_RANGED

/obj/item/mecha_parts/mecha_equipment/weapon/honker/action(target, list/modifiers)
	if(!chassis)
		return FALSE
	if(energy_drain && chassis.get_charge() < energy_drain)
		return FALSE
	if(!equip_ready)
		return FALSE

	playsound(chassis, 'sound/items/airhorn.ogg', 100, TRUE)
	chassis.occupant_message("<font color='red' size='5'>HONK</font>")
	for(var/mob/living/carbon/M in ohearers(6, chassis))
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(H.check_ear_prot() >= HEARING_PROTECTION_TOTAL)
				continue
		to_chat(M, "<font color='red' size='7'>HONK</font>")
		M.SetSleeping(0)
		M.Stuttering(40 SECONDS)
		M.Deaf(60 SECONDS)
		M.Weaken(6 SECONDS)
		if(prob(30))
			M.Stun(20 SECONDS)
			M.Paralyse(8 SECONDS)
		else
			M.Jitter(1000 SECONDS)
		///else the mousetraps are useless
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(isobj(H.shoes) && !HAS_TRAIT(H.shoes, TRAIT_NODROP))
				var/thingy = H.shoes
				H.drop_item_ground(H.shoes)
				GLOB.move_manager.move_away(thingy, chassis, 15, 2, timeout = 2 SECONDS)
	for(var/obj/mecha/combat/reticence/R in oview(6, chassis))
		R.occupant_message("\The [R] has protected you from [chassis]'s HONK at the cost of some power.")
		R.use_power(R.get_charge() / 4)

	chassis.use_power(energy_drain)
	var/turf/T = get_turf(src)
	add_attack_logs(chassis.occupant, target, "used a Mecha Honker", ATKLOG_MOST)
	add_game_logs("used a Mecha Honker in [COORD(T)]", chassis.occupant)
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic
	name = "General Ballisic Weapon"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/action_checks(atom/target)
	if(..())
		if(projectiles > 0)
			return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_WEAPON_BALLISTIC,
		"max_ammo" = initial(projectiles),
		"total_ammo" = projectiles
	)

	return data

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/proc/rearm()
	if(projectiles < initial(projectiles))
		var/projectiles_to_add = initial(projectiles) - projectiles
		while(chassis.get_charge() >= projectile_energy_cost && projectiles_to_add)
			projectiles++
			projectiles_to_add--
			chassis.use_power(projectile_energy_cost)
	playsound(src, 'sound/weapons/gun_interactions/rearm.ogg', 50, TRUE)
	return

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/handle_ui_act(action, list/params)
	if(action == "rearm")
		rearm()
		return TRUE

	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine
	name = "FNX-99 \"Hades\" Carbine"
	gender = MALE
	icon_state = "mecha_carbine"
	origin_tech = "materials=4;combat=4"
	equip_cooldown = 0.8 SECONDS
	projectile = /obj/projectile/bullet/incendiary/shell/dragonsbreath/mecha
	fire_sound = 'sound/weapons/gunshots/1m90.ogg'
	projectiles = 24
	projectile_energy_cost = 15
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/silenced
	name = "S.H.H. \"Quietus\" Carbine"
	fire_sound = 'sound/weapons/gunshots/1suppres.ogg'
	icon_state = "mecha_mime"
	equip_cooldown = 1.5 SECONDS
	projectile = /obj/projectile/bullet/mime
	projectiles = 20
	projectile_energy_cost = 50
	module_type = MECH_EQUIPMENT_MIME

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot
	name = "LBX AC 10 \"Scattershot\""
	icon_state = "mecha_scatter"
	origin_tech = "combat=4"
	equip_cooldown = 2 SECONDS
	projectile = /obj/projectile/bullet/midbullet
	fire_sound = 'sound/weapons/gunshots/1shotgun_auto.ogg'
	projectiles = 40
	projectile_energy_cost = 25
	projectiles_per_shot = 4
	variance = 25
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/riot
	name = "LBX AC 9 \"Riot Scattershot\""
	origin_tech = "combat=2, materials=2"
	projectile = /obj/projectile/bullet/pellet/rubber
	projectiles = 32
	projectile_energy_cost = 75
	variance = 15
	pb_knockback = 3
	harmful = FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/syndi
	name = "LBX AC 11 \"Ram\""
	desc = "Minotaur go brr right into your face!"
	equip_cooldown = 0.8 SECONDS
	projectile = /obj/projectile/bullet/pellet/flechette
	projectiles = 50
	projectile_energy_cost = 10 // сохраняется то же энергопотребление при увеличенном дпс
	projectiles_per_shot = 5
	variance = 15

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/lmg
	name = "Ultra AC 2"
	icon_state = "mecha_uac2"
	origin_tech = "combat=4"
	equip_cooldown = 1.2 SECONDS
	projectile = /obj/projectile/bullet/weakbullet3
	fire_sound = 'sound/weapons/gunshots/1mg2.ogg'
	projectiles = 300
	projectile_energy_cost = 20
	projectiles_per_shot = 3
	variance = 6
	projectile_delay = 2
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/lmg/syndi
	name = "AC 2 \"Special\""
	desc = "Cr20c inside!"
	equip_cooldown = 0.8 SECONDS
	projectile = /obj/projectile/bullet/midbullet_AC2S
	projectile_energy_cost = 14

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/lmg/dual
	name = "XMG-9 Autocannon"
	projectiles_per_shot = 6

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/amlg
	name = "AMLG-90"
	icon_state = "mecha_amlg90"
	origin_tech = "combat=4"
	equip_cooldown = 1.2 SECONDS
	projectile = /obj/projectile/beam/laser
	fire_sound = 'sound/weapons/gunshots/gunshot_lascarbine.ogg'
	projectiles = 150
	projectile_energy_cost = 40
	projectiles_per_shot = 3
	variance = 6
	projectile_delay = 2
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack
	name = "SRM-8 Light Missile Rack"
	gender = FEMALE
	icon_state = "mecha_missilerack_six"
	origin_tech = "combat=5;materials=4;engineering=4"
	projectile = /obj/item/missile/light
	fire_sound = 'sound/weapons/gunshots/1launcher.ogg'
	projectiles = 8
	projectile_energy_cost = 1000
	equip_cooldown = 6 SECONDS
	var/missile_speed = 2
	var/missile_range = 30
	harmful = TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE
	var/obj/item/missile/M = new projectile(chassis.loc)
	M.primed = 1
	playsound(chassis, fire_sound, 50, TRUE)
	M.throw_at(target, missile_range, missile_speed, spin = FALSE)
	projectiles--
	var/turf/T = get_turf(src)
	add_attack_logs(chassis.occupant, target, "fired a [src]", ATKLOG_FEW)
	add_game_logs("Fired a [src] in [COORD(T)]", chassis.occupant)
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/heavy
	name = "SRX-13 Heavy Missile Launcher"
	icon_state = "mecha_missilerack"
	projectile = /obj/item/missile/heavy

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/heavy/get_ru_names()
	return alist(
		NOMINATIVE = "тяжёлая пусковая ракетная установка SRX-13",
		GENITIVE = "тяжёлой пусковой ракетной установки SRX-13",
		DATIVE = "тяжёлой пусковой ракетной установке SRX-13",
		ACCUSATIVE = "тяжёлую пусковую ракетную установку SRX-13",
		INSTRUMENTAL = "тяжёлой пусковой ракетной установкой SRX-13",
		PREPOSITIONAL = "тяжёлой пусковой ракетной установке SRX-13",
	)

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/medium
	name = "SRM-8 Missile Rack"
	icon_state = "mecha_missilerack"
	projectile = /obj/item/missile

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/medium/get_ru_names()
	return alist(
		NOMINATIVE = "пусковая ракетная установка SRM-8",
		GENITIVE = "пусковой ракетной установки SRM-8",
		DATIVE = "пусковой ракетной установке SRM-8",
		ACCUSATIVE = "пусковую ракетную установку SRM-8",
		INSTRUMENTAL = "пусковой ракетной установкой SRM-8",
		PREPOSITIONAL = "пусковой ракетной установке SRM-8",
	)

/obj/item/missile
	icon = 'icons/obj/weapons/grenade.dmi'
	icon_state = "missile"
	var/primed = null
	throwforce = 15

/obj/item/missile/proc/primed_explosion(atom/hit_atom)
	explosion(hit_atom, devastation_range = 0, heavy_impact_range = 2, light_impact_range = 3, flash_range = 4, adminlog = FALSE)

/obj/item/missile/heavy/primed_explosion(atom/hit_atom)
	explosion(hit_atom, devastation_range = 2, heavy_impact_range = 3, light_impact_range = 4, flash_range = 6, adminlog = FALSE)

/obj/item/missile/light/primed_explosion(atom/hit_atom)
	explosion(hit_atom, devastation_range = 0, heavy_impact_range = 0, light_impact_range = 2, flash_range = 4, adminlog = FALSE)

/obj/item/missile/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(primed)
		primed_explosion(hit_atom)
		qdel(src)
	else
		..()
	return

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang
	name = "SGL-6 Flashbang Launcher"
	icon_state = "mecha_grenadelnchr"
	origin_tech = "combat=4;engineering=4"
	projectile = /obj/item/grenade/flashbang
	fire_sound = 'sound/weapons/gunshots/1grenlauncher.ogg'
	projectiles = 6
	missile_speed = 1.5
	projectile_energy_cost = 800
	var/det_time = 20

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE
	var/obj/item/grenade/flashbang/F = new projectile(chassis.loc)
	playsound(chassis, fire_sound, 50, TRUE)
	F.throw_at(target, missile_range, missile_speed)
	projectiles--
	spawn(det_time)
		F.prime()
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang//Because I am a heartless bastard -Sieve
	name = "SOB-3 Clusterbang Launcher"
	desc = "Оружие для боевых экзоскелетов. Запускает активированные кассетные светошумовые гранаты. Ну и чудовище."
	origin_tech = "combat=4;materials=4"
	projectiles = 3
	projectile = /obj/item/grenade/clusterbuster
	projectile_energy_cost = 1600 //getting off cheap seeing as this is 3 times the flashbangs held in the grenade launcher.
	equip_cooldown = 9 SECONDS

// Limited version of the clusterbang launcher that can't reload
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang/limited/projectiles/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_WEAPON_BALLISTIC,
		"max_ammo" = 0,
		"total_ammo" = projectiles
	)

	return data

//Extra bit of security
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang/limited/rearm()
	return

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar
	name = "Banana Mortar"
	icon_state = "mecha_bananamrtr"
	projectile = /obj/item/grown/bananapeel
	fire_sound = 'sound/items/bikehorn.ogg'
	projectiles = 15
	missile_speed = 1.5
	projectile_energy_cost = 100
	equip_cooldown = 2 SECONDS
	harmful = FALSE
	module_type = MECH_EQUIPMENT_CLOWN

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE
	var/obj/item/grown/bananapeel/B = new projectile(chassis.loc)
	playsound(chassis, fire_sound, 60, TRUE)
	B.throw_at(target, missile_range, missile_speed)
	projectiles--
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar
	name = "Mousetrap Mortar"
	icon_state = "mecha_mousetrapmrtr"
	projectile = /obj/item/assembly/mousetrap
	fire_sound = 'sound/items/bikehorn.ogg'
	projectiles = 15
	missile_speed = 1.5
	projectile_energy_cost = 100
	equip_cooldown = 1 SECONDS
	harmful = FALSE
	module_type = MECH_EQUIPMENT_CLOWN

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE
	var/obj/item/assembly/mousetrap/M = new projectile(chassis.loc)
	M.secured = 1
	playsound(chassis, fire_sound, 60, TRUE)
	M.throw_at(target, missile_range, missile_speed)
	projectiles--
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/bola
	name = "PCMK-6 Bola Launcher"
	gender = MALE
	icon_state = "mecha_bola"
	origin_tech = "combat=4;engineering=4"
	projectile = /obj/item/restraints/legcuffs/bola
	fire_sound = 'sound/weapons/grenadelaunch.ogg'
	projectiles = 10
	missile_speed = 1
	projectile_energy_cost = 50
	equip_cooldown = 1 SECONDS
	harmful = FALSE
	module_type = MECH_EQUIPMENT_GYGAX

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/bola/action(target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!is_faced_target(target))
		return FALSE
	var/obj/item/restraints/legcuffs/bola/M = new projectile(chassis.loc)
	playsound(chassis, fire_sound, 50, TRUE)
	M.throw_at(target, missile_range, missile_speed)
	projectiles--
	start_cooldown()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/plasma
	equip_cooldown = 1 SECONDS
	name = "217-D Heavy Plasma Cutter"
	gender = MALE
	desc = "Устройство, выпускающее резонансные импульсы плазмы на чрезвычайно высокой скорости. Они способны дробить породу и разрушать твёрдые препятствия."
	icon_state = "mecha_plasmacutter"
	item_state = "plasmacutter"
	lefthand_file = 'icons/mob/inhands/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/guns_righthand.dmi'
	energy_drain = 30
	origin_tech = "materials=3;plasmatech=4;engineering=3"
	projectile = /obj/projectile/plasma/adv/mech
	fire_sound = 'sound/weapons/gunshots/1laser5.ogg'
	harmful = TRUE
	module_type = MECH_EQUIPMENT_WORKING

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mecha_kineticgun
	equip_cooldown = 1 SECONDS
	name = "Exosuit Proto-kinetic Accelerator"
	gender = MALE
	desc = "Шахтёрский инструмент экзоскелета, наносящий повышенный урон при низком давлении. Питание от бортового источника позволяет ему действовать на большей дистанции, чем ручной версии."
	icon_state = "mecha_kineticgun"
	energy_drain = 50
	projectile = /obj/projectile/kinetic/mech
	fire_sound = 'sound/weapons/kenetic_accel.ogg'
	module_type = ALL

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/laser::name)
		return ..()
	return alist(
		NOMINATIVE = "лазер CH-PS \"Фаердарт\"",
		GENITIVE = "лазера CH-PS \"Фаердарт\"",
		DATIVE = "лазеру CH-PS \"Фаердарт\"",
		ACCUSATIVE = "лазер CH-PS \"Фаердарт\"",
		INSTRUMENTAL = "лазером CH-PS \"Фаердарт\"",
		PREPOSITIONAL = "лазере CH-PS \"Фаердарт\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/disabler/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/disabler/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/disabler::name)
		return ..()
	return alist(
		NOMINATIVE = "дизейблер CH-PD",
		GENITIVE = "дизейблера CH-PD",
		DATIVE = "дизейблеру CH-PD",
		ACCUSATIVE = "дизейблер CH-PD",
		INSTRUMENTAL = "дизейблером CH-PD",
		PREPOSITIONAL = "дизейблере CH-PD",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy::name)
		return ..()
	return alist(
		NOMINATIVE = "лазерная пушка CH-LC \"Солярис\"",
		GENITIVE = "лазерной пушки CH-LC \"Солярис\"",
		DATIVE = "лазерной пушке CH-LC \"Солярис\"",
		ACCUSATIVE = "лазерную пушку CH-LC \"Солярис\"",
		INSTRUMENTAL = "лазерной пушкой CH-LC \"Солярис\"",
		PREPOSITIONAL = "лазерной пушке CH-LC \"Солярис\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/ion/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/ion/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/ion::name)
		return ..()
	return alist(
		NOMINATIVE = "тяжёлая ионная пушка mkIV",
		GENITIVE = "тяжёлой ионной пушки mkIV",
		DATIVE = "тяжёлой ионной пушке mkIV",
		ACCUSATIVE = "тяжёлую ионную пушку mkIV",
		INSTRUMENTAL = "тяжёлой ионной пушкой mkIV",
		PREPOSITIONAL = "тяжёлой ионной пушке mkIV",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/tesla/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/tesla/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/tesla::name)
		return ..()
	return alist(
		NOMINATIVE = "пушка Теслы P-X",
		GENITIVE = "пушки Теслы P-X",
		DATIVE = "пушке Теслы P-X",
		ACCUSATIVE = "пушку Теслы P-X",
		INSTRUMENTAL = "пушкой Теслы P-X",
		PREPOSITIONAL = "пушке Теслы P-X",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/xray/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/xray/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/xray::name)
		return ..()
	return alist(
		NOMINATIVE = "рентгеновский проектор S-1",
		GENITIVE = "рентгеновского проектора S-1",
		DATIVE = "рентгеновскому проектору S-1",
		ACCUSATIVE = "рентгеновский проектор S-1",
		INSTRUMENTAL = "рентгеновским проектором S-1",
		PREPOSITIONAL = "рентгеновском проекторе S-1",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/immolator/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/immolator/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/immolator::name)
		return ..()
	return alist(
		NOMINATIVE = "иммолятор ZFI",
		GENITIVE = "иммолятора ZFI",
		DATIVE = "иммолятору ZFI",
		ACCUSATIVE = "иммолятор ZFI",
		INSTRUMENTAL = "иммолятором ZFI",
		PREPOSITIONAL = "иммоляторе ZFI",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/taser/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/taser/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/taser::name)
		return ..()
	return alist(
		NOMINATIVE = "встроенный тазер PBT \"Усмиритель\"",
		GENITIVE = "встроенного тазера PBT \"Усмиритель\"",
		DATIVE = "встроенному тазеру PBT \"Усмиритель\"",
		ACCUSATIVE = "встроенный тазер PBT \"Усмиритель\"",
		INSTRUMENTAL = "встроенным тазером PBT \"Усмиритель\"",
		PREPOSITIONAL = "встроенном тазере PBT \"Усмиритель\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/honker/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/honker/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/honker::name)
		return ..()
	return alist(
		NOMINATIVE = "ХоНкЕР БаБаХ 5000",
		GENITIVE = "ХоНкЕР БаБаХ 5000",
		DATIVE = "ХоНкЕР БаБаХ 5000",
		ACCUSATIVE = "ХоНкЕР БаБаХ 5000",
		INSTRUMENTAL = "ХоНкЕР БаБаХ 5000",
		PREPOSITIONAL = "ХоНкЕР БаБаХ 5000",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine::name)
		return ..()
	return alist(
		NOMINATIVE = "карабин FNX-99 \"Аид\"",
		GENITIVE = "карабина FNX-99 \"Аид\"",
		DATIVE = "карабину FNX-99 \"Аид\"",
		ACCUSATIVE = "карабин FNX-99 \"Аид\"",
		INSTRUMENTAL = "карабином FNX-99 \"Аид\"",
		PREPOSITIONAL = "карабине FNX-99 \"Аид\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/silenced/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/silenced/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/silenced::name)
		return ..()
	return alist(
		NOMINATIVE = "карабин S.H.H. \"Квиетус\"",
		GENITIVE = "карабина S.H.H. \"Квиетус\"",
		DATIVE = "карабину S.H.H. \"Квиетус\"",
		ACCUSATIVE = "карабин S.H.H. \"Квиетус\"",
		INSTRUMENTAL = "карабином S.H.H. \"Квиетус\"",
		PREPOSITIONAL = "карабине S.H.H. \"Квиетус\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot::name)
		return ..()
	return alist(
		NOMINATIVE = "LBX AC 10 \"Скаттершот\"",
		GENITIVE = "LBX AC 10 \"Скаттершот\"",
		DATIVE = "LBX AC 10 \"Скаттершот\"",
		ACCUSATIVE = "LBX AC 10 \"Скаттершот\"",
		INSTRUMENTAL = "LBX AC 10 \"Скаттершот\"",
		PREPOSITIONAL = "LBX AC 10 \"Скаттершот\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/riot/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/riot/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/riot::name)
		return ..()
	return alist(
		NOMINATIVE = "LBX AC 9 \"Райот Скаттершот\"",
		GENITIVE = "LBX AC 9 \"Райот Скаттершот\"",
		DATIVE = "LBX AC 9 \"Райот Скаттершот\"",
		ACCUSATIVE = "LBX AC 9 \"Райот Скаттершот\"",
		INSTRUMENTAL = "LBX AC 9 \"Райот Скаттершот\"",
		PREPOSITIONAL = "LBX AC 9 \"Райот Скаттершот\"",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack::name)
		return ..()
	return alist(
		NOMINATIVE = "лёгкая ракетная установка SRM-8",
		GENITIVE = "лёгкой ракетной установки SRM-8",
		DATIVE = "лёгкой ракетной установке SRM-8",
		ACCUSATIVE = "лёгкую ракетную установку SRM-8",
		INSTRUMENTAL = "лёгкой ракетной установкой SRM-8",
		PREPOSITIONAL = "лёгкой ракетной установке SRM-8",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang::name)
		return ..()
	return alist(
		NOMINATIVE = "пусковая установка светошумовых гранат SGL-6",
		GENITIVE = "пусковой установки светошумовых гранат SGL-6",
		DATIVE = "пусковой установке светошумовых гранат SGL-6",
		ACCUSATIVE = "пусковую установку светошумовых гранат SGL-6",
		INSTRUMENTAL = "пусковой установкой светошумовых гранат SGL-6",
		PREPOSITIONAL = "пусковой установке светошумовых гранат SGL-6",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang/clusterbang::name)
		return ..()
	return alist(
		NOMINATIVE = "пусковая установка кассетных светошумовых гранат SOB-3",
		GENITIVE = "пусковой установки кассетных светошумовых гранат SOB-3",
		DATIVE = "пусковой установке кассетных светошумовых гранат SOB-3",
		ACCUSATIVE = "пусковую установку кассетных светошумовых гранат SOB-3",
		INSTRUMENTAL = "пусковой установкой кассетных светошумовых гранат SOB-3",
		PREPOSITIONAL = "пусковой установке кассетных светошумовых гранат SOB-3",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar::name)
		return ..()
	return alist(
		NOMINATIVE = "банановая мортира",
		GENITIVE = "банановой мортиры",
		DATIVE = "банановой мортире",
		ACCUSATIVE = "банановую мортиру",
		INSTRUMENTAL = "банановой мортирой",
		PREPOSITIONAL = "банановой мортире",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar::name)
		return ..()
	return alist(
		NOMINATIVE = "мортира мышеловок",
		GENITIVE = "мортиры мышеловок",
		DATIVE = "мортире мышеловок",
		ACCUSATIVE = "мортиру мышеловок",
		INSTRUMENTAL = "мортирой мышеловок",
		PREPOSITIONAL = "мортире мышеловок",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/bola/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/bola/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/bola::name)
		return ..()
	return alist(
		NOMINATIVE = "боломёт PCMK-6",
		GENITIVE = "боломёта PCMK-6",
		DATIVE = "боломёту PCMK-6",
		ACCUSATIVE = "боломёт PCMK-6",
		INSTRUMENTAL = "боломётом PCMK-6",
		PREPOSITIONAL = "боломёте PCMK-6",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/plasma/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/plasma/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/plasma::name)
		return ..()
	return alist(
		NOMINATIVE = "тяжёлый плазменный резак 217-D",
		GENITIVE = "тяжёлого плазменного резака 217-D",
		DATIVE = "тяжёлому плазменному резаку 217-D",
		ACCUSATIVE = "тяжёлый плазменный резак 217-D",
		INSTRUMENTAL = "тяжёлым плазменным резаком 217-D",
		PREPOSITIONAL = "тяжёлом плазменном резаке 217-D",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mecha_kineticgun/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mecha_kineticgun/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/weapon/energy/mecha_kineticgun::name)
		return ..()
	return alist(
		NOMINATIVE = "протокинетический акселератор экзоскелета",
		GENITIVE = "протокинетического акселератора экзоскелета",
		DATIVE = "протокинетическому акселератору экзоскелета",
		ACCUSATIVE = "протокинетический акселератор экзоскелета",
		INSTRUMENTAL = "протокинетическим акселератором экзоскелета",
		PREPOSITIONAL = "протокинетическом акселераторе экзоскелета",
	)
