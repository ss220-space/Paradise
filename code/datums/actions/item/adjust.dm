/datum/action/item_action/adjust
	name = "Поднять/Опустить предмет"

/datum/action/item_action/adjust/New(Target)
	..()
	var/obj/item/item_target = target
	name = "Поднять/Опустить [item_target.declent_ru(ACCUSATIVE)]"

/datum/action/item_action/adjust/do_effect(trigger_flags)
	if(!isclothing(target))
		CRASH("adjust_visor action attempted to trigger on a non-clothing atom [target] ([target?.type]) owned by [owner] ([owner?.type]!")
	var/obj/item/clothing/as_clothing = target
	as_clothing.adjust_visor(owner)
	return TRUE

/datum/action/item_action/adjust_visor
	name = "Поднять/Опустить визор"

/datum/action/item_action/adjust_visor/New(Target)
	..()
	var/obj/item/item_target = target
	name = "Поднять/Опустить визор [item_target.declent_ru(GENITIVE)] Visor"
