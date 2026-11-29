

// ***********************************************************
// Candy! Delicious and sugary candy!
// Separated for organization and such
// ***********************************************************

//Candy / Candy Ingredients
//Subclass so we can pass on values
/obj/item/reagent_containers/food/snacks/candy
	name = "generic candy"
	desc = "It's placeholder flavored. This shouldn't be seen."
	icon = 'icons/obj/food/candy.dmi'
	icon_state = "candy"
	tastes = list("candy" = 1)
	foodtype = SUGAR

// ***********************************************************
// Candy Ingredients / Flavorings / Byproduct
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/caramel
	name = "caramel"
	desc = "Chewy and dense, yet it practically melts in your mouth!"
	icon_state = "caramel"
	filling_color = "#DB944D"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 2, /datum/reagent/consumable/sugar = 2)

/obj/item/reagent_containers/food/snacks/candy/toffee
	name = "toffee"
	desc = "A hard, brittle candy with a distinctive taste."
	icon_state = "toffee"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/nougat
	name = "nougat"
	desc = "A soft, chewy candy commonly found in candybars."
	icon_state = "nougat"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/taffy
	name = "saltwater taffy"
	desc = "Old fashioned saltwater taffy. Chewy!"
	icon_state = "candy1"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/taffy/Initialize(mapload)
	. = ..()
	icon_state = pick("candy1", "candy2", "candy3", "candy4", "candy5")

/obj/item/reagent_containers/food/snacks/candy/fudge
	name = "fudge"
	desc = "Chocolate fudge, a timeless classic treat."
	icon_state = "fudge"
	filling_color = "#7D5F46"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 3, /datum/reagent/consumable/chocolate = 6)

/obj/item/reagent_containers/food/snacks/candy/fudge/peanut
	name = "peanut fudge"
	desc = "Chocolate fudge, with bits of peanuts mixed in. People with nut allergies shouldn't eat this."
	icon_state = "fudge_peanut"

/obj/item/reagent_containers/food/snacks/candy/fudge/cherry
	name = "chocolate cherry fudge"
	desc = "Chocolate fudge surrounding sweet cherries. Good for tricking kids into eating some fruit."
	icon_state = "fudge_cherry"
	foodtype = SUGAR | FRUIT

/obj/item/reagent_containers/food/snacks/candy/fudge/cookies_n_cream
	name = "cookies 'n' cream fudge"
	desc = "An extra creamy fudge with bits of real chocolate cookie mixed in. Crunchy!"
	icon_state = "fudge_cookies_n_cream"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 6, /datum/reagent/consumable/chocolate = 6)

/obj/item/reagent_containers/food/snacks/candy/fudge/turtle
	name = "turtle fudge"
	desc = "Chocolate fudge with caramel and nuts. It doesn't contain real turtles, thankfully."
	icon_state = "fudge_turtle"

// ***********************************************************
// Candy Products (Pre-existing)
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/mre
	name = "MRE"
	desc = "Meal ready to eat."
	trash = /obj/item/trash/candy
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/sugar = 10)

/obj/item/reagent_containers/food/snacks/candy/donor
	name = "donor candy"
	desc = "A little treat for blood donors."
	trash = /obj/item/trash/candy
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/candy_corn
	name = "candy corn"
	desc = "It's a handful of candy corn. Cannot be stored in a detective's hat, alas."
	icon_state = "candycorn"
	filling_color = "#FFFCB0"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 1)
	tastes = list("candy corn" = 1)

// ***********************************************************
// Candy Products (plain / unflavored)
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/cotton
	name = "cotton candy"
	desc = "Light and fluffy, it's like eating a cloud made from sugar!"
	icon_state = "cottoncandy_plain"
	trash = /obj/item/c_tube
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/sugar = 10)

/obj/item/reagent_containers/food/snacks/candy/candybar
	name = "candy"
	desc = "A chocolate candybar, wrapped in a bit of foil."
	trash = /obj/item/trash/candy
	filling_color = "#7D5F46"
	bitesize = 3
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/chocolate = 1)
	tastes = list("chocolate" = 1)

/obj/item/reagent_containers/food/snacks/candy/candycane
	name = "candy cane"
	desc = "A festive mint candy cane."
	icon_state = "candycane"
	filling_color = "#F2F2F2"
	list_reagents = list(/datum/reagent/minttoxin = 1, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/gummybear
	name = "gummy bear"
	desc = "A small edible bear. It's squishy and chewy!"
	icon_state = "gbear"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/gummyworm
	name = "gummy worm"
	desc = "An edible worm, made from gelatin."
	icon_state = "gworm"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/jellybean
	name = "jelly bean"
	desc = "A candy bean, guarenteed to not give you gas."
	icon_state = "jbean"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/jawbreaker
	name = "jawbreaker"
	desc = "An unbelievably hard candy. The name is fitting."
	icon_state = "jawbreaker"
	filling_color = "#ED0758"
	bitesize = 0.1	//this is gonna take a while, you'll be working at this all shift.
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/cash
	name = "candy cash"
	desc = "Not legal tender. Tasty though."
	icon_state = "candy_cash"
	filling_color = "#302000"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("chocolate" = 1)

/obj/item/reagent_containers/food/snacks/candy/coin
	name = "chocolate coin"
	desc = "Probably won't work in the vending machines."
	icon_state = "choc_coin"
	filling_color = "#302000"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("chocolate" = 1)

/obj/item/reagent_containers/food/snacks/candy/gum
	name = "bubblegum"
	desc = "Chewy!"
	icon_state = "bubblegum"
	trash = /obj/item/trash/gum
	filling_color = "#FF7495"
	bitesize = 0.2
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/sucker
	name = "sucker"
	desc = "For being such a good sport!"
	icon_state = "sucker"
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/sucker/lollipop
	name = "lollipop"
	desc = "For being such a courage patient!"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 2)

/obj/item/reagent_containers/food/snacks/candy/sucker/lollipop/Initialize(mapload)
	. = ..()
	icon_state = pick("sucker_blue", "sucker_green", "sucker_orange", "sucker_purple", "sucker_red", "sucker_yellow")

// ***********************************************************
// Gummy Bear Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/gummybear/red
	desc = "A small edible bear. It's red!"
	icon_state = "gbear_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/blue
	desc = "A small edible bear. It's blue!"
	icon_state = "gbear_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/poison
	desc = "A small edible bear. It's blue!"
	icon_state = "gbear_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)

/obj/item/reagent_containers/food/snacks/candy/gummybear/green
	desc = "A small edible bear. It's green!"
	icon_state = "gbear_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/yellow
	desc = "A small edible bear. It's yellow!"
	icon_state = "gbear_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/orange
	desc = "A small edible bear. It's orange!"
	icon_state = "gbear_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/purple
	desc = "A small edible bear. It's purple!"
	icon_state = "gbear_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/wtf
	desc = "A small bear. Wait... what?"
	icon_state = "gbear_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Gummy Worm Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/gummyworm/red
	desc = "An edible worm, made from gelatin. It's red!"
	icon_state = "gworm_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/blue
	desc = "An edible worm, made from gelatin. It's blue!"
	icon_state = "gworm_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/poison
	desc = "An edible worm, made from gelatin. It's blue!"
	icon_state = "gworm_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)
	foodtype = SUGAR | TOXIC

/obj/item/reagent_containers/food/snacks/candy/gummyworm/green
	desc = "An edible worm, made from gelatin. It's green!"
	icon_state = "gworm_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/yellow
	desc = "An edible worm, made from gelatin. It's yellow!"
	icon_state = "gworm_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/orange
	desc = "An edible worm, made from gelatin. It's orange!"
	icon_state = "gworm_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/purple
	desc = "An edible worm, made from gelatin. It's purple!"
	icon_state = "gworm_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/wtf
	desc = "An edible worm. Did it just move?"
	icon_state = "gworm_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Jelly Bean Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/jellybean/red
	desc = "A candy bean, guarenteed to not give you gas. It's red!"
	icon_state = "jbean_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/blue
	desc = "A candy bean, guarenteed to not give you gas. It's blue!"
	icon_state = "jbean_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/poison
	desc = "A candy bean, guarenteed to not give you gas. It's blue!"
	icon_state = "jbean_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)

/obj/item/reagent_containers/food/snacks/candy/jellybean/green
	desc = "A candy bean, guarenteed to not give you gas. It's green!"
	icon_state = "jbean_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/yellow
	desc = "A candy bean, guarenteed to not give you gas. It's yellow!"
	icon_state = "jbean_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/orange
	desc = "A candy bean, guarenteed to not give you gas. It's orange!"
	icon_state = "jbean_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/purple
	desc = "A candy bean, guarenteed to not give you gas. It's purple!"
	icon_state = "jbean_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/chocolate
	desc = "A candy bean, guarenteed to not give you gas. It's chocolate!"
	icon_state = "jbean_choc"
	filling_color = "#302000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/chocolate = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/popcorn
	desc = "A candy bean, guarenteed to not give you gas. It's popcorn flavored!"
	icon_state = "jbean_popcorn"
	filling_color = "#664330"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/nutriment = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/cola
	desc = "A candy bean, guarenteed to not give you gas. It's Cola flavored!"
	icon_state = "jbean_cola"
	filling_color = "#102000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/cold/space_cola = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/drgibb
	desc = "A candy bean, guarenteed to not give you gas. It's Dr. Gibb flavored!"
	icon_state = "jbean_cola"
	filling_color = "#102000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/cold/dr_gibb = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/coffee
	desc = "A candy bean, guarenteed to not give you gas. It's Coffee flavored!"
	icon_state = "jbean_choc"
	filling_color = "#482000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/coffee = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/wtf
	desc = "A candy bean, guarenteed to not give you gas. You aren't sure what color it is."
	icon_state = "jbean_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Cotton Candy Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/cotton/red
	icon_state = "cottoncandy_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/cherryjelly = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/blue
	icon_state = "cottoncandy_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/berryjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/poison
	icon_state = "cottoncandy_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 20)

/obj/item/reagent_containers/food/snacks/candy/cotton/green
	icon_state = "cottoncandy_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/limejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/yellow
	icon_state = "cottoncandy_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/lemonjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/orange
	icon_state = "cottoncandy_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/orangejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/purple
	icon_state = "cottoncandy_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/grapejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/pink
	icon_state = "cottoncandy_pink"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/watermelonjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/rainbow
	name = "rainbow cotton candy"
	icon_state = "cottoncandy_rainbow"
	filling_color = "#C8A5DC"
	list_reagents = list(/datum/reagent/medicine/omnizine = 20)

/obj/item/reagent_containers/food/snacks/candy/cotton/bad_rainbow
	name = "bad rainbow cotton candy"
	icon_state = "cottoncandy_rainbow"
	filling_color = "#32127A"
	list_reagents = list(/datum/reagent/sulfonal = 20)
	log_eating = TRUE

// ***********************************************************
// Candybar Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/confectionery
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/chocolate = 1)

/obj/item/reagent_containers/food/snacks/candy/confectionery/rice
	name = "Asteroid Crunch Bar"
	desc = "Crunchy rice deposits in delicious chocolate! A favorite of miners galaxy-wide."
	icon_state = "asteroidcrunch"
	trash = /obj/item/trash/candy
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/toffee
	name = "Yum-Baton Bar"
	desc = "Chocolate and toffee in the shape of a baton. Security sure knows how to pound these down!"
	icon_state = "yumbaton"
	belt_icon = "yumbaton"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel
	name = "Malper Bar"
	desc = "A chocolate syringe filled with a caramel injection. Just what the doctor ordered!"
	icon_state = "malper"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel_nougat
	name = "Toxins Test Bar"
	desc = "An explosive combination of chocolate, caramel, and nougat. Research has never been so tasty!"
	icon_state = "toxinstest"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/nougat
	name = "Tool-erone Bar"
	desc = "Chocolate-covered nougat, shaped like a wrench. Great for an engineer on the go!"
	icon_state = "toolerone"
	filling_color = "#7D5F46"

// ***********************************************************
// Carbon dulce
// ***********************************************************

/obj/item/reagent_containers/food/snacks/sugar_coal
	name = "Sugar coal"
	desc = "That's a sugar candy! You weren't naughty this year, that's a sweet joke from Los Reyes Magos. Feliz Navidad y Año Nuevo!"
	icon = 'icons/obj/items.dmi'
	icon_state = "sugar_coal"
	tastes = list("Sugar" = 2, "charcoal" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 4, /datum/reagent/medicine/charcoal = 2)
	bitecount = 1
	bitesize = 4
	filling_color = "#2c2b2b"

/obj/item/reagent_containers/food/snacks/sugar_coal/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5,5)
	pixel_y = rand(-5,5)

/obj/item/reagent_containers/food/snacks/candy/dead_moroz
	name = "Chocolate dead moroz"
	desc = "Новогодняя шоколадная конфета в яркой обертке."
	icon_state = "choco_dead_moroz_cover"
	trash = /obj/item/trash/choco_dead_moroz
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/chocolate = 4)
	var/unwrapped = FALSE

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадный дед мороз",
		GENITIVE = "шоколадного деда мороза",
		DATIVE = "шоколадному деду морозу",
		ACCUSATIVE = "шоколадного деда мороза",
		INSTRUMENTAL = "шоколадным дедом морозом",
		PREPOSITIONAL = "шоколадном деде морозе",
	)

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/update_icon_state()
	if(!unwrapped)
		icon_state = "choco_dead_moroz_cover"
	else if(bitecount >= 2)
		icon_state = "choco_dead_moroz_bite"
	else
		icon_state = "choco_dead_moroz"

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/attack_self(mob/user)
	if(!unwrapped)
		unwrapped = TRUE
		update_icon(UPDATE_ICON_STATE)
		playsound(user, 'sound/effects/pageturn2.ogg', 50, TRUE)
	else
		return ..()

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/attack(mob/living/M, mob/living/user, def_zone)
	if(!unwrapped)
		user.balloon_alert(user, "снимите обертку!")
		return FALSE
	return ..()

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/On_Consume(mob/living/eater)
	if(bitecount >= 1)
		icon_state = "choco_dead_moroz_bite"
	..()

/obj/item/reagent_containers/food/snacks/candy/choco_medal
	name = "Chocolate medal"
	desc = "Шоколадная медаль. Почти как настоящая!"
	icon_state = "choco_medal_cover"
	item_state = "choco_medal_cover"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("chocolate" = 1)
	var/unwrapped = FALSE

/obj/item/reagent_containers/food/snacks/candy/choco_medal/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная медаль",
		GENITIVE = "шоколадной медали",
		DATIVE = "шоколадной медали",
		ACCUSATIVE = "шоколадную медаль",
		INSTRUMENTAL = "шоколадной медалью",
		PREPOSITIONAL = "шоколадной медали",
	)

/obj/item/reagent_containers/food/snacks/candy/choco_medal/update_icon_state()
	if(!unwrapped)
		icon_state = "choco_medal_cover"
	else if(bitecount >= 1)
		icon_state = "choco_medal_bite"
	else
		icon_state = "choco_medal"

/obj/item/reagent_containers/food/snacks/candy/choco_medal/attack_self(mob/user)
	if(!unwrapped)
		unwrapped = TRUE
		update_icon(UPDATE_ICON_STATE)
		item_state = "choco_medal"
		playsound(user, 'sound/effects/pageturn2.ogg', 50, TRUE)

/obj/item/reagent_containers/food/snacks/candy/choco_medal/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag || !unwrapped)
		return ..()

	if(istype(target, /obj/item/clothing/under))
		if(bitecount > 0)
			return

		var/obj/item/clothing/under/uniform = target
		var/obj/item/clothing/accessory/medal/choco_medal/M = new(get_turf(user))
		uniform.attach_accessory(M, user, unequip = FALSE)
		to_chat(user, span_notice("Вы прикрепляете [declent_ru(ACCUSATIVE)] к комбинезону как медаль."))
		qdel(src)
		return

	return ..()

/obj/item/reagent_containers/food/snacks/candy/choco_medal/attack(mob/living/M, mob/living/user, def_zone)
	if(!unwrapped)
		user.balloon_alert(user, "снимите обертку!")
		return FALSE
	return ..()

/obj/item/reagent_containers/food/snacks/candy/choco_medal/On_Consume(mob/living/eater)
	if(bitecount >= 1)
		icon_state = "choco_medal_bite"
	..()
