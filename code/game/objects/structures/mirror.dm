//wip wip wup
/obj/structure/mirror
	name = "mirror"
	desc = "Свет мой, зеркальце, скажи: кто на станции всех робастнее?"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "mirror"
	anchored = TRUE
	max_integrity = 200
	integrity_failure = 100
	flags_ricochet = RICOCHET_SHINY | RICOCHET_HARD | RICOCHET_SPECIAL
	var/list/ui_users = list()

/obj/structure/mirror/get_ru_names()
	return alist(
		NOMINATIVE = "зеркало",
		GENITIVE = "зеркала",
		DATIVE = "зеркалу",
		ACCUSATIVE = "зеркало",
		INSTRUMENTAL = "зеркалом",
		PREPOSITIONAL = "зеркале",
	)

/obj/structure/mirror/Initialize(mapload, newdir = SOUTH, building = FALSE)
	. = ..()
	if(building)
		switch(newdir)
			if(NORTH)
				pixel_y = -32
			if(SOUTH)
				pixel_y = 32
			if(EAST)
				pixel_x = -32
			if(WEST)
				pixel_x = 32
	GLOB.mirrors += src

/obj/structure/mirror/Destroy()
	QDEL_LIST_ASSOC_VAL(ui_users)
	GLOB.mirrors -= src
	return ..()

/obj/structure/mirror/attack_hand(mob/user)
	if(broken)
		return

	if(ishuman(user))
		var/datum/ui_module/appearance_changer/AC = ui_users[user]
		if(!AC)
			AC = new(src, user)
			AC.name = "Нанозеркало SalonPro"
			AC.flags = APPEARANCE_ALL_BODY
			if(iswryn(user))
				AC.flags -= APPEARANCE_HAIR
			ui_users[user] = AC
		add_fingerprint(user)
		AC.ui_interact(user)

/obj/structure/mirror/obj_break(damage_flag, mapload)
	if(!broken && !(obj_flags & NODECONSTRUCT))
		icon_state = "mirror_broke"
		if(!mapload)
			playsound(src, SFX_SHATTER, 70, TRUE)
		if(desc == initial(desc))
			desc = "Семь лет несчастий!"
		broken = TRUE
		GLOB.mirrors -= src

/obj/structure/mirror/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] откручивать зеркало."), span_notice("Вы начинаете откручивать зеркало."))
	if(!I.use_tool(src, user, 30, volume = I.tool_volume))
		return
	if(broken)
		user.visible_message(span_notice("[user] сбрасыва[PLUR_ET_YUT(user)] осколки на пол."), span_notice("Вы сбрасываете осколки на пол."))
		new /obj/item/shard(get_turf(user))
	else
		user.visible_message(span_notice("[user] осторожно став[PLUR_IT_YAT(user)] зеркало на пол."), span_notice("Вы осторожно ставите зеркало на пол."))
		new /obj/item/mounted/mirror(get_turf(user))
	qdel(src)

/obj/structure/mirror/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		if(!disassembled)
			new /obj/item/shard( src.loc )
	qdel(src)

/obj/structure/mirror/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			playsound(src, 'sound/effects/hit_on_shattered_glass.ogg', 70, TRUE)
		if(BURN)
			playsound(src, 'sound/effects/hit_on_shattered_glass.ogg', 70, TRUE)

/obj/structure/mirror/handle_ricochet(obj/projectile/P)
	if(!anchored)
		return FALSE

	if(broken)
		if(prob(90))
			return FALSE
	else if(prob(70))
		return FALSE

	return ..()

/obj/item/mounted/mirror
	name = "mirror"
	desc = "Some reflective glass ready to be hung on a wall. Don't break it!"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "mirror"

/obj/item/mounted/mirror/do_build(turf/on_wall, mob/user)
	var/obj/structure/mirror/M = new /obj/structure/mirror(get_turf(user), get_dir(on_wall, user), 1)
	transfer_fingerprints_to(M)
	qdel(src)

/obj/structure/mirror/magic
	name = "magic mirror"
	icon_state = "magic_mirror"

/obj/structure/mirror/magic/get_ru_names()
	return alist(
		NOMINATIVE = "волшебное зеркало",
		GENITIVE = "волшебного зеркала",
		DATIVE = "волшебному зеркалу",
		ACCUSATIVE = "волшебное зеркало",
		INSTRUMENTAL = "волшебным зеркалом",
		PREPOSITIONAL = "волшебном зеркале",
	)

/obj/structure/mirror/magic/attack_hand(mob/user)
	if(!ishuman(user) || broken)
		return

	var/mob/living/carbon/human/H = user
	var/static/list/options = list("Имя" = "Name", "Внешность" = "Body", "Голос" = "Voice")
	var/choice = tgui_input_list(user, "Что вы хотите изменить?", "Волшебное преображение", options)

	add_fingerprint(user)

	switch(options[choice])
		if("Name")
			var/newname = tgui_input_text(H, "Как вас теперь зовут?", "Смена имени", H.name, max_length = MAX_NAME_LEN)

			if(!newname)
				return
			H.real_name = newname
			H.name = newname
			if(H.dna)
				H.dna.real_name = newname
			if(H.mind)
				H.mind.name = newname

			if(newname)
				curse(user)

		if("Body")
			var/list/race_list = list(SPECIES_HUMAN)
			race_list += CONFIG_GET(str_list/playable_species)

			var/datum/ui_module/appearance_changer/AC = ui_users[user]
			if(!AC)
				AC = new(src, user)
				AC.name = "Волшебное зеркало"
				AC.flags = APPEARANCE_ALL
				AC.whitelist = race_list
				AC.wizard_mirror = TRUE
				ui_users[user] = AC
			AC.ui_interact(user)

		if("Voice")
			var/static/list/voice_options = list("Comic Sans" = "Comic Sans", "Wingdings" = "Wingdings", "Шведский" = "Swedish", "Староимперский" = "Староимперский", "Немота" = "Mute")
			var/voice_choice = tgui_input_list(user, "Как изменить голос?", "Голосовые эффекты", voice_options)
			var/voice_mutation
			switch(voice_options[voice_choice])
				if("Comic Sans")
					voice_mutation = GLOB.comicblock
				if("Wingdings")
					voice_mutation = GLOB.wingdingsblock
				if("Swedish")
					voice_mutation = GLOB.swedeblock
				if("Староимперский")
					voice_mutation = GLOB.auld_imperial_block
				if("Mute")
					if(HAS_TRAIT_FROM(user, TRAIT_MUTE, "mirror"))
						REMOVE_TRAIT(user, TRAIT_MUTE, "mirror")
					else
						ADD_TRAIT(user, TRAIT_MUTE, "mirror")
			if(voice_mutation)
				H.force_gene_block(voice_mutation, !H.dna.GetSEState(voice_mutation))

			if(voice_choice)
				curse(user)

/obj/structure/mirror/magic/ui_close(mob/user)
	curse(user)

/obj/structure/mirror/magic/attackby(obj/item/I, mob/living/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/structure/mirror/magic/proc/curse(mob/living/user)
	return
