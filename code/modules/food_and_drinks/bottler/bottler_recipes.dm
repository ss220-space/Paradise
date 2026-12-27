
/datum/bottler_recipe
	var/name = ""
	/// Localized label printed on the finished bottle or can.
	var/ru_name
	var/description = ""
	var/list/ingredients[3]
	var/datum/reagent/result = null

/* Example of how a bottler_recipe should look:
/datum/bottler_recipe/example
	name = "Example"
	description = "This is an example."
	ingredients = list(thing_1, thing_2, thing_3)
	result = /datum/reagent/water

The ingredients list must have 3 non-null entries.
Failing to ensure the list has EXACTLY 3 entries (unless the system is updated in the future to use a different number) will result in runtimes.
There is no excuse to do this wrong now that there is an example for you. --FalseIncarnate
*/

/datum/bottler_recipe/Paradise_Punch
	name = "Paradise Punch"
	ru_name = "Райский удар"
	description = "Каков рай на вкус? Попробуйте и узнаете."
	ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/grapes,
		/obj/item/reagent_containers/food/snacks/grown/banana,
		/obj/item/reagent_containers/food/snacks/grown/cherries,
	)
	result = /datum/reagent/consumable/drink/paradise_punch

/datum/bottler_recipe/Applepocalypse
	name = "Apple-pocalypse"
	ru_name = "Яблокопокалипсис"
	description = "Если бы судный день был фруктом, то наверняка яблоком."
	ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/apple,
	)
	result = "apple-pocalypse"

/datum/bottler_recipe/Berry_Banned2 // Berry_Banned2 must be first in recipes list, before Berry_Banned, since we are using poison berries specifically
	name = "Berry Banned"
	ru_name = "Забаненный плод"
	description = "Причина бана: исключительный вкус."
	ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/berries/poison,
		/obj/item/reagent_containers/food/snacks/grown/berries/poison,
		/obj/item/reagent_containers/food/snacks/grown/berries/poison,
	)
	result = /datum/reagent/consumable/drink/berry_banned2

/datum/bottler_recipe/Berry_Banned
	name = "Berry Banned"
	ru_name = "Забаненный плод"
	description = "Причина бана: исключительный вкус."
	ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/berries,
		/obj/item/reagent_containers/food/snacks/grown/berries,
		/obj/item/reagent_containers/food/snacks/grown/berries,
	)
	result = /datum/reagent/consumable/drink/apple_pocalypse

/datum/bottler_recipe/Blackeye_Brew
	name = "Blackeye Brew"
	ru_name = "Черноглазое варево"
	description = "Мягкое и нежное, словно лысина ассистента. Говорят, его выдерживали тридцать лет."
	ingredients = list(
		/obj/item/reagent_containers/cup/soda_cans/cola,
		/obj/item/reagent_containers/food/snacks/grown/sugarcane,
		/obj/item/reagent_containers/food/snacks/icecream,
	)
	result = /datum/reagent/consumable/drink/blackeye_brew

/datum/bottler_recipe/Grape_Granade
	name = "Grape Granade"
	ru_name = "Гранатовый взрыв"
	description = "Взрывной вкус винограда. Любимый напиток бойцов ОБР по всей системе."
	ingredients = list(
		/obj/item/reagent_containers/cup/soda_cans/grape_juice,
		/obj/item/reagent_containers/food/snacks/grown/grapes,
		/obj/item/flash,
	)
	result = /datum/reagent/consumable/drink/grape_granade

/datum/bottler_recipe/Meteor_Malt
	name = "Meteor Malt"
	ru_name = "Метеорный солод"
	description = "Внимание: солодовый напиток на встречном курсе с вашими вкусовыми рецепторами."
	ingredients = list(
		/obj/item/stack/ore,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
		/obj/item/stack/ore,
	)
	result = /datum/reagent/consumable/drink/meteor_malt

/datum/bottler_recipe/moonlight_skuma
	name = "Moon'drin"
	ru_name = "Мун'дрин"
	description = "Мун'лин двойной перегонки. Таяры любят его за мягкий мятный вкус."
	ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/moonlight,
		/obj/item/reagent_containers/food/snacks/grown/moonlight,
		/obj/item/reagent_containers/food/snacks/grown/moonlight,
	)
	result = /datum/reagent/consumable/ethanol/moonlight_skuma
