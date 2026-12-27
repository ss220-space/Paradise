// Bluespace crystals, used in telescience and when crushed it will blink you to a random turf.
/obj/item/stack/ore/bluespace_crystal
	name = "bluespace crystal"
	gender = MALE
	desc = "Светящийся блюспейс-кристалл. Природа его свойств до конца не изучена. Выглядит хрупким."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "bluespace_crystal"
	w_class = WEIGHT_CLASS_TINY
	materials = list(MAT_BLUESPACE = MINERAL_MATERIAL_AMOUNT)
	origin_tech = "bluespace=6;materials=3"
	points = 50
	var/blink_range = 8 // The teleport range when crushed/thrown at someone.
	refined_type = /obj/item/stack/sheet/bluespace_crystal
	usesound = 'sound/items/deconstruct.ogg'

/obj/item/stack/ore/bluespace_crystal/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-кристалл",
		GENITIVE = "блюспейс-кристалла",
		DATIVE = "блюспейс-кристаллу",
		ACCUSATIVE = "блюспейс-кристалл",
		INSTRUMENTAL = "блюспейс-кристаллом",
		PREPOSITIONAL = "блюспейс-кристалле",
	)

/obj/item/stack/ore/bluespace_crystal/attack_self_tk(mob/user)
	return

/obj/item/stack/ore/bluespace_crystal/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	scatter_atom()

/obj/item/stack/ore/bluespace_crystal/attack_self(mob/user)
	var/crystal_name = declent_ru(ACCUSATIVE)
	if(do_after(user, 1 SECONDS, user))
		var/mob/living/carbon/human/bs_user = user
		if(use(1))
			blink_mob(bs_user)
			bs_user.adjustStaminaLoss(33) // same as taser ; balance ideas - increase staminoloss / time to crush, move staminaLoss before blink or even do_after, replace if(do_after...) and if(use(1))
			bs_user.visible_message(span_notice("[bs_user] раздавлива[PLUR_ET_YUT(bs_user)] [crystal_name]!"))
	else
		to_chat(user, span_notice("Вам нужно оставаться неподвижным, чтобы раздавить [crystal_name]."))

/obj/item/stack/ore/bluespace_crystal/proc/blink_mob(mob/living/L)
	if(!is_teleport_allowed(L.z))
		src.visible_message(span_warning("Осколки [declent_ru(GENITIVE)] начинают быстро вибрировать и исчезают."))
		qdel(src)
		return
	do_teleport(L, get_turf(L), blink_range, asoundin = 'sound/effects/phasein.ogg')

/obj/item/stack/ore/bluespace_crystal/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	if(isliving(hit_atom))
		blink_mob(hit_atom)
	qdel(src)

/obj/item/stack/ore/bluespace_crystal/five
	amount = 5

// Bluespace crystal fragments (stops point farming)
/obj/item/stack/ore/bluespace_crystal/refined
	name = "refined bluespace crystal"
	desc = "Блюспейс-кристалл, извлечённый из поликристалла."
	points = 0
	refined_type = null

/obj/item/stack/ore/bluespace_crystal/refined/get_ru_names()
	return alist(
		NOMINATIVE = "очищенный блюспейс-кристалл",
		GENITIVE = "очищенного блюспейс-кристалла",
		DATIVE = "очищенному блюспейс-кристаллу",
		ACCUSATIVE = "очищенный блюспейс-кристалл",
		INSTRUMENTAL = "очищенным блюспейс-кристаллом",
		PREPOSITIONAL = "очищенном блюспейс-кристалле",
	)

// Artifical bluespace crystal, doesn't give you much research.
/obj/item/stack/ore/bluespace_crystal/artificial
	name = "artificial bluespace crystal"
	desc = "Искусственно созданный блюспейс-кристалл. Выглядит хрупким."
	origin_tech = "bluespace=3;plasmatech=4"
	materials = list(MAT_BLUESPACE=MINERAL_MATERIAL_AMOUNT * 0.5)
	blink_range = 4 // Not as good as the organic stuff!
	points = 0 // nice try
	refined_type = null

/obj/item/stack/ore/bluespace_crystal/artificial/get_ru_names()
	return alist(
		NOMINATIVE = "искусственный блюспейс-кристалл",
		GENITIVE = "искусственного блюспейс-кристалла",
		DATIVE = "искусственному блюспейс-кристаллу",
		ACCUSATIVE = "искусственный блюспейс-кристалл",
		INSTRUMENTAL = "искусственным блюспейс-кристаллом",
		PREPOSITIONAL = "искусственном блюспейс-кристалле",
	)

// Polycrystals, aka stacks

GLOBAL_LIST_INIT(bluespace_crystal_recipes, list(new/datum/stack_recipe("Breakdown into bluespace crystal", /obj/item/stack/ore/bluespace_crystal/refined, 1)))

/obj/item/stack/sheet/bluespace_crystal
	name = "bluespace polycrystal"
	gender = MALE
	icon = 'icons/obj/telescience.dmi'
	icon_state = "polycrystal"
	protolathe_name = "bluespace_polycrystal"
	desc = "Стабильный поликристалл из сплавленных блюспейс-кристаллов. Можно отколоть отдельный кристалл."
	origin_tech = "bluespace=6;materials=3"
	merge_type = /obj/item/stack/sheet/bluespace_crystal
	materials = list(MAT_BLUESPACE = MINERAL_MATERIAL_AMOUNT)
	attack_verb = list("блюспейс полиударил", "блюспейс полиогрел", "блюспейс полистукнул", "блюспейс полисокрушил")
	point_value = 30

/obj/item/stack/sheet/bluespace_crystal/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-поликристалл",
		GENITIVE = "блюспейс-поликристалла",
		DATIVE = "блюспейс-поликристаллу",
		ACCUSATIVE = "блюспейс-поликристалл",
		INSTRUMENTAL = "блюспейс-поликристаллом",
		PREPOSITIONAL = "блюспейс-поликристалле",
	)

/obj/item/stack/sheet/bluespace_crystal/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.bluespace_crystal_recipes

