/obj/item/storage/box/syndicate/Initialize(mapload, list/bundle)
	. = ..()
	if(bundle)
		for(var/index in bundle)
			switch(index)
				if("Name")
					name = bundle[index]
				if("Desc")
					desc = bundle[index]
				else
					var/number = bundle[index]
					for(var/i in 1 to number)
						new index(src)

/obj/item/storage/box/syndie_kit
	name = "Box"
	gender = MALE
	icon_state = "box_of_doom"
	item_state = "syndie"

/obj/item/storage/box/syndie_kit/get_ru_names()
	return alist(
		NOMINATIVE = "коробка",
		GENITIVE = "коробки",
		DATIVE = "коробке",
		ACCUSATIVE = "коробку",
		INSTRUMENTAL = "коробкой",
		PREPOSITIONAL = "коробке",
	)

/obj/item/storage/box/syndie_kit/mantisblade
	name = "mantis blade kit"
	desc = "Коробка, содержащая 2 клинка богомола."
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/mantisblade/get_ru_names()
	return alist(
		NOMINATIVE = "набор клинков богомола",
		GENITIVE = "набора клинков богомола",
		DATIVE = "набору клинков богомола",
		ACCUSATIVE = "набор клинков богомола",
		INSTRUMENTAL = "набором клинков богомола",
		PREPOSITIONAL = "наборе клинков богомола",
	)

/obj/item/storage/box/syndie_kit/mantisblade/populate_contents()
	new /obj/item/autoimplanter/oneuse/mantisblade(src)
	new /obj/item/autoimplanter/oneuse/mantisblade/l(src)

/obj/item/storage/box/syndie_kit/space
	name = "Boxed Space Suit and Helmet"
	can_hold = list(
		/obj/item/clothing/suit/space/syndicate/black/red,
		/obj/item/clothing/head/helmet/space/syndicate/black/red,
		/obj/item/tank/internals/emergency_oxygen/engi/syndi,
		/obj/item/clothing/mask/gas/syndicate,
		/obj/item/tank/jetpack/oxygen/harness,
	)
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/space/populate_contents()
	new /obj/item/clothing/suit/space/syndicate/black/red(src)
	new /obj/item/clothing/head/helmet/space/syndicate/black/red(src)
	new /obj/item/clothing/mask/gas/syndicate(src)
	new /obj/item/tank/internals/emergency_oxygen/engi/syndi(src)
	new /obj/item/tank/jetpack/oxygen/harness(src)

/obj/item/storage/box/syndie_kit/hardsuit
	name = "Boxed Blood Red Suit and Helmet"
	can_hold = list(/obj/item/clothing/suit/space/hardsuit/syndi, /obj/item/tank/internals/emergency_oxygen/engi/syndi, /obj/item/clothing/mask/gas/syndicate)
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/hardsuit/populate_contents()
	new /obj/item/clothing/suit/space/hardsuit/syndi(src)
	new /obj/item/clothing/mask/gas/syndicate(src)
	new /obj/item/tank/internals/emergency_oxygen/engi/syndi(src)

/obj/item/storage/box/syndie_kit/chameleon_hardsuit
	name = "oxygen deprivation first aid kit"
	desc = "A first aid kit that contains four pills of salbutamol, which is able to counter injuries caused by suffocation. Also contains a health analyzer to determine the health of the patient."
	icon_state = "o2"
	item_state = "firstaid-o2"
	can_hold = list(
		/obj/item/clothing/suit/space/hardsuit/contractor/agent,
		/obj/item/tank/internals/emergency_oxygen/engi/syndi,
		/obj/item/clothing/mask/gas/syndicate,
	)
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/counterfeiter_bundle
	name = "Counterfeiter Bundle"
	desc = "A box containing all the neccessary equipment to forge stamps and insignias, making the user capable of faking any Nanotrasen documents."

/obj/item/storage/box/syndie_kit/counterfeiter_bundle/populate_contents()
	new /obj/item/stamp/chameleon(src)
	new /obj/item/pen/fakesign(src)

/obj/item/storage/box/syndie_kit/chameleon_hardsuit/populate_contents()
	new /obj/item/clothing/suit/space/hardsuit/contractor/agent(src)
	new /obj/item/clothing/mask/gas/syndicate(src)
	new /obj/item/tank/internals/emergency_oxygen/engi/syndi(src)

/obj/item/storage/box/syndie_kit/conversion
	name = "box (CK)"

/obj/item/storage/box/syndie_kit/conversion/populate_contents()
	new /obj/item/conversion_kit(src)
	new /obj/item/ammo_box/speedloader/a357(src)

/obj/item/storage/box/syndie_kit/emp
	name = "boxed EMP kit"

/obj/item/storage/box/syndie_kit/emp/populate_contents()
	new /obj/item/grenade/empgrenade(src)
	new /obj/item/grenade/empgrenade(src)
	new /obj/item/implanter/emp/(src)

/obj/item/storage/box/syndie_kit/c4
	name = "Pack of C-4 Explosives"

/obj/item/storage/box/syndie_kit/c4/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/grenade/plastic/c4(src)

/obj/item/storage/box/syndie_kit/t4
	name = "Pack of T-4 Explosives"
	desc = "Contains five T4 breaching charges."

/obj/item/storage/box/syndie_kit/t4/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/grenade/plastic/x4/thermite(src)

/obj/item/storage/box/syndie_kit/t4P
	name = "Small pack of T-4 Explosives"
	desc = "Contains three T4 breaching charges."

/obj/item/storage/box/syndie_kit/t4P/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/grenade/plastic/x4/thermite(src)

/obj/item/storage/box/syndie_kit/throwing_weapons
	name = "boxed throwing kit"
	can_hold = list(
		/obj/item/throwing_star,
		/obj/item/restraints/legcuffs/bola/tactical,
	)
	max_combined_w_class = 16
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/throwing_weapons/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/throwing_star(src)
	new /obj/item/restraints/legcuffs/bola/tactical(src)
	new /obj/item/restraints/legcuffs/bola/tactical(src)
	new /obj/item/restraints/legcuffs/bola/tactical(src)

/obj/item/storage/box/syndie_kit/sarin
	name = "sarin gas grenades"
	desc = "Коробка, содержащая гранаты с зарином."

/obj/item/storage/box/syndie_kit/sarin/get_ru_names()
	return alist(
		NOMINATIVE = "набор зариновых гранат",
		GENITIVE = "набора зариновых гранат",
		DATIVE = "набору зариновых гранат",
		ACCUSATIVE = "набор зариновых гранат",
		INSTRUMENTAL = "набором зариновых гранат",
		PREPOSITIONAL = "наборе зариновых гранат",
	)
/obj/item/storage/box/syndie_kit/sarin/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/grenade/chem_grenade/saringas(src)

/obj/item/storage/box/syndie_kit/bioterror
	name = "bioterror syringe kit"
	desc = "Коробка, содержащая семь шприцов \"Биотеррор\"."

/obj/item/storage/box/syndie_kit/bioterror/get_ru_names()
	return alist(
		NOMINATIVE = "набор шприцов \"Биотеррор\"",
		GENITIVE = "набора шприцов \"Биотеррор\"",
		DATIVE = "набору шприцов \"Биотеррор\"",
		ACCUSATIVE = "набор шприцов \"Биотеррор\"",
		INSTRUMENTAL = "набором шприцов \"Биотеррор\"",
		PREPOSITIONAL = "наборе шприцов \"Биотеррор\"",
	)

/obj/item/storage/box/syndie_kit/bioterror/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/reagent_containers/syringe/bioterror(src)

/obj/item/storage/box/syndie_kit/caneshotgun
	name = "cane gun kit"
	desc = "Коробка, содержащая дробовик-трость и патроны к нему."

/obj/item/storage/box/syndie_kit/caneshotgun/get_ru_names()
	return alist(
		NOMINATIVE = "набор дробовика-трости",
		GENITIVE = "набора дробовика-трости",
		DATIVE = "набору дробовика-трости",
		ACCUSATIVE = "набор дробовика-трости",
		INSTRUMENTAL = "набором дробовика-трости",
		PREPOSITIONAL = "наборе дробовика-трости",
	)

/obj/item/storage/box/syndie_kit/caneshotgun/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/ammo_casing/shotgun/assassination(src)
	new /obj/item/gun/projectile/revolver/doublebarrel/improvised/cane(src)

/obj/item/storage/box/syndie_kit/fake_revolver
	name = "trick revolver kit"
	desc = "Коробка с револьвером для розыгрышей."

/obj/item/storage/box/syndie_kit/fake_revolver/get_ru_names()
	return alist(
		NOMINATIVE = "набор револьвера для розыгрышей",
		GENITIVE = "набора револьвера для розыгрышей",
		DATIVE = "набору револьвера для розыгрышей",
		ACCUSATIVE = "набор револьвера для розыгрышей",
		INSTRUMENTAL = "набором револьвера для розыгрышей",
		PREPOSITIONAL = "наборе револьвера для розыгрышей",
	)

/obj/item/storage/box/syndie_kit/fake_revolver/populate_contents()
	new /obj/item/toy/russian_revolver/trick_revolver(src)

/obj/item/storage/box/syndie_kit/mimery
	name = "advanced mimery kit"
	desc = "Коробка, содержащая 2 книги по продвинутыми пантомимами."

/obj/item/storage/box/syndie_kit/mimery/get_ru_names()
	return alist(
		NOMINATIVE = "набор продвинутых пантомим",
		GENITIVE = "набора продвинутых пантомим",
		DATIVE = "набору продвинутых пантомим",
		ACCUSATIVE = "набор продвинутых пантомим",
		INSTRUMENTAL = "набором продвинутых пантомим",
		PREPOSITIONAL = "наборе продвинутых пантомим",
	)

/obj/item/storage/box/syndie_kit/mimery/populate_contents()
	new /obj/item/spellbook/oneuse/mime/greaterwall(src)
	new	/obj/item/spellbook/oneuse/mime/fingergun(src)

/obj/item/storage/box/syndie_kit/atmosn2ogrenades
	name = "atmos N2O grenades kit"
	desc = "Коробка, содержащая 2 кластерные гранаты наполненные газом N2O."

/obj/item/storage/box/syndie_kit/atmosn2ogrenades/get_ru_names()
	return alist(
		NOMINATIVE = "набор усыпляющих газовых кластерных гранат",
		GENITIVE = "набора усыпляющих газовых кластерных гранат",
		DATIVE = "набору усыпляющих газовых кластерных гранат",
		ACCUSATIVE = "набор усыпляющих газовых кластерных гранат",
		INSTRUMENTAL = "набором усыпляющих газовых кластерных гранат",
		PREPOSITIONAL = "наборе усыпляющих газовых кластерных гранат",
	)

/obj/item/storage/box/syndie_kit/atmosn2ogrenades/populate_contents()
	new /obj/item/grenade/clusterbuster/n2o(src)
	new /obj/item/grenade/clusterbuster/n2o(src)

/obj/item/storage/box/syndie_kit/atmosfiregrenades
	name = "plasma fire grenades kit"
	desc = "Коробка, содержащая 2 кластерные гранаты наполненные газообразной плазмой."

/obj/item/storage/box/syndie_kit/atmosfiregrenades/get_ru_names()
	return alist(
		NOMINATIVE = "набор плазменных газовых кластерных гранат",
		GENITIVE = "набора плазменных газовых кластерных гранат",
		DATIVE = "набору плазменных газовых кластерных гранат",
		ACCUSATIVE = "набор плазменных газовых кластерных гранат",
		INSTRUMENTAL = "набором плазменных газовых кластерных гранат",
		PREPOSITIONAL = "наборе плазменных газовых кластерных гранат",
	)

/obj/item/storage/box/syndie_kit/atmosfiregrenades/populate_contents()
	new /obj/item/grenade/clusterbuster/plasma(src)
	new /obj/item/grenade/clusterbuster/plasma(src)

/obj/item/storage/box/syndie_kit/missionary_set
	name = "missionary starter kit"
	desc = "Коробка, содержащая Библию, комплект одежды и посох."

/obj/item/storage/box/syndie_kit/missionary_set/get_ru_names()
	return alist(
		NOMINATIVE = "стартовый набор миссионера",
		GENITIVE = "стартового набора миссионера",
		DATIVE = "стартовому набору миссионера",
		ACCUSATIVE = "стартовый набор миссионера",
		INSTRUMENTAL = "стартовым набором миссионера",
		PREPOSITIONAL = "стартовом наборе миссионера",
	)

/obj/item/storage/box/syndie_kit/missionary_set/populate_contents()
	new /obj/item/nullrod/missionary_staff(src)
	new /obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe(src)
	var/obj/item/storage/bible/B = new /obj/item/storage/bible(src)
	if(prob(25))	//an omen of success to come?
		B.deity_name = "Success"
		B.icon_state = "bible_greentext"
		B.item_state = "greentext"

/obj/item/storage/box/syndie_kit/cutouts
	name = "adaptive cardboard figure kit"
	desc = "Коробка, содерржащая адаптивные картонные фигуры и баллончик с краской."

/obj/item/storage/box/syndie_kit/cutouts/get_ru_names()
	return alist(
		NOMINATIVE = "набор адаптивных картонных фигур",
		GENITIVE = "набора адаптивных картонных фигур",
		DATIVE = "набору адаптивных картонных фигур",
		ACCUSATIVE = "набор адаптивных картонных фигур",
		INSTRUMENTAL = "набором адаптивных картонных фигур",
		PREPOSITIONAL = "наборе адаптивных картонных фигур",
	)

/obj/item/storage/box/syndie_kit/cutouts/populate_contents()
	for(var/i in 1 to 3)
		new/obj/item/twohanded/cardboard_cutout/adaptive(src)
	new/obj/item/toy/crayon/spraycan(src)

/obj/item/storage/box/syndie_kit/bonerepair
	name = "emergency nanite kit"
	desc = "Коробка, содержащая инъектор с нанокальцием и руководство по применению."

/obj/item/storage/box/syndie_kit/bonerepair/get_ru_names()
	return alist(
		NOMINATIVE = "набор инъектора с нанокальцием",
		GENITIVE = "набора инъектора с нанокальцием",
		DATIVE = "набору инъектора с нанокальцием",
		ACCUSATIVE = "набор инъектора с нанокальцием",
		INSTRUMENTAL = "набором инъектора с нанокальцием",
		PREPOSITIONAL = "наборе инъектора с нанокальцием",
	)

/obj/item/storage/box/syndie_kit/bonerepair/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector/nanocalcium(src)
	var/obj/item/paper/P = new /obj/item/paper(src)
	P.name = "Prototype nanite repair guide" // The instructions need to be revised.
	P.desc = "For when you want to safely get off Mr Bones' Wild Ride."
	P.info = {"
<font face="Verdana" color=black></font><font face="Verdana" color=black><center><b>Prototype Emergency Repair Nanites</b><hr></center><br><br>

<b>Usage:</b> <br><br><br>

<font size = "1">This is a highly experimental prototype chemical designed to repair damaged bones, organs, and treat interenal bleeding of soldiers in the field, use only as a last resort. The autoinjector contains prototype nanites bearing a classifed payload. The nanites will simultaneously shut down body systems whilst aiding in repair.<br><br><br>Warning: Side effects can cause temporary paralysis, loss of co-ordination and sickness. <b>Do not use with any kind of stimulant or drugs. Serious damage can occur!</b><br><br><br>

To apply, hold the injector a short distance away from the outer thigh before applying firmly to the skin surface. The process of repairing should begin repair after a short time, during which you are advised to remain still. <br><br><br><br>After use you are advised to see a doctor at the next available opportunity. Mild scarring and tissue damage may occur after use. This is a prototype. We are not liable for any bone spurs, cancers, extra limbs, or creation of new viruses from use of the product.</font><br><hr></font>
	"}

/obj/item/storage/box/syndie_kit/chameleon
	name = "chameleon kit"
	desc = "Коробка, содержащая комплект одежды, оснащённый технологией \"Хамелеон\"."

/obj/item/storage/box/syndie_kit/chameleon/get_ru_names()
	return alist(
		NOMINATIVE = "набор одежды \"Хамелеон\"",
		GENITIVE = "набора одежды \"Хамелеон\"",
		DATIVE = "набору одежды \"Хамелеон\"",
		ACCUSATIVE = "набор одежды \"Хамелеон\"",
		INSTRUMENTAL = "набором одежды \"Хамелеон\"",
		PREPOSITIONAL = "наборе одежды \"Хамелеон\"",
	)

/obj/item/storage/box/syndie_kit/chameleon/populate_contents()
	new /obj/item/clothing/under/chameleon(src)
	new /obj/item/clothing/suit/chameleon(src)
	new /obj/item/clothing/gloves/chameleon(src)
	new /obj/item/clothing/shoes/chameleon(src)
	new /obj/item/clothing/glasses/chameleon(src)
	new /obj/item/clothing/head/chameleon(src)
	new /obj/item/clothing/mask/chameleon(src)
	new /obj/item/storage/backpack/chameleon(src)
	new /obj/item/radio/headset/chameleon(src)
	new /obj/item/clothing/neck/chameleon(src)
	new /obj/item/stamp/chameleon(src)
	new /obj/item/pda/chameleon(src)
	new /obj/item/pen/fakesign(src)

/obj/item/storage/box/syndie_kit/plasma_chameleon
	name = "plasmaman chameleon kit"
	desc = "Коробка, содержащая комплект одежды для плазмолюдов, оснащённый технологией \"Хамелеон\"."

/obj/item/storage/box/syndie_kit/plasma_chameleon/get_ru_names()
	return alist(
		NOMINATIVE = "набор одежды \"Хамелеон\" для плазмолюдов",
		GENITIVE = "набора одежды \"Хамелеон\" для плазмолюдов",
		DATIVE = "набору одежды \"Хамелеон\" для плазмолюдов",
		ACCUSATIVE = "набор одежды \"Хамелеон\" для плазмолюдов",
		INSTRUMENTAL = "набором одежды \"Хамелеон\" для плазмолюдов",
		PREPOSITIONAL = "наборе одежды \"Хамелеон\" для плазмолюдов",
	)

/obj/item/storage/box/syndie_kit/plasma_chameleon/populate_contents()
	new /obj/item/clothing/under/plasmaman/chameleon(src)
	new /obj/item/clothing/suit/chameleon(src)
	new /obj/item/clothing/gloves/chameleon(src)
	new /obj/item/clothing/shoes/chameleon(src)
	new /obj/item/clothing/glasses/chameleon(src)
	new /obj/item/clothing/head/helmet/space/plasmaman/chameleon(src)
	new /obj/item/clothing/mask/chameleon(src)
	new /obj/item/storage/backpack/chameleon(src)
	new /obj/item/radio/headset/chameleon(src)
	new /obj/item/stamp/chameleon(src)
	new /obj/item/pda/chameleon(src)
	new /obj/item/pen/fakesign(src)

/obj/item/storage/box/syndie_kit/dart_gun
	name = "dart gun kit"
	desc = "Коробка, содержащая миниатюрную версию обычного шприцемёта."

/obj/item/storage/box/syndie_kit/dart_gun/get_ru_names()
	return alist(
		NOMINATIVE = "набор дротикового пистолета",
		GENITIVE = "набора дротикового пистолета",
		DATIVE = "набору дротикового пистолета",
		ACCUSATIVE = "набор дротикового пистолета",
		INSTRUMENTAL = "набором дротикового пистолета",
		PREPOSITIONAL = "наборе дротикового пистолета",
	)

/obj/item/storage/box/syndie_kit/dart_gun/populate_contents()
	new /obj/item/gun/syringe/syndicate(src)
	new /obj/item/reagent_containers/syringe/capulettium_plus(src)
	new /obj/item/reagent_containers/syringe/sarin(src)
	new /obj/item/reagent_containers/syringe/pancuronium(src)

/obj/item/storage/box/syndie_kit/nuke
	name = "box"  // Stealth, because you will spawn with a box.
	icon_state = "box"

/obj/item/storage/box/syndie_kit/nuke/get_ru_names()
	return alist(
		NOMINATIVE = "коробка",
		GENITIVE = "коробки",
		DATIVE = "коробке",
		ACCUSATIVE = "коробку",
		INSTRUMENTAL = "коробкой",
		PREPOSITIONAL = "коробке",
	)

/obj/item/storage/box/syndie_kit/nuke/populate_contents()
	new /obj/item/screwdriver/nuke(src)
	new /obj/item/nuke_core_container(src)
	new /obj/item/paper/guides/antag/nuke_instructions(src)

/obj/item/storage/box/syndie_kit/supermatter
	name = "box"  // Stealth, because you will spawn with a box.
	icon_state = "box"

/obj/item/storage/box/syndie_kit/supermatter/get_ru_names()
	return alist(
		NOMINATIVE = "коробка",
		GENITIVE = "коробки",
		DATIVE = "коробке",
		ACCUSATIVE = "коробку",
		INSTRUMENTAL = "коробкой",
		PREPOSITIONAL = "коробке",
	)

/obj/item/storage/box/syndie_kit/supermatter/populate_contents()
	new /obj/item/scalpel/supermatter(src)
	new /obj/item/retractor/supermatter(src)
	new /obj/item/nuke_core_container/supermatter(src)
	new /obj/item/paper/guides/antag/supermatter_sliver(src)

/obj/item/storage/box/syndie_kit/genes
	name = "genetic superiority bundle"
	desc = "Коробка, содержащая шприцы с сильными генетическими модификациями."

/obj/item/storage/box/syndie_kit/genes/get_ru_names()
	return alist(
		NOMINATIVE = "набор генетического превосходства",
		GENITIVE = "набора генетического превосходства",
		DATIVE = "набору генетического превосходства",
		ACCUSATIVE = "набор генетического превосходства",
		INSTRUMENTAL = "набором генетического превосходства",
		PREPOSITIONAL = "наборе генетического превосходства",
	)

/obj/item/storage/box/syndie_kit/genes/populate_contents()
	new /obj/item/dnainjector/hulkmut(src)
	new /obj/item/dnainjector/xraymut(src)
	new /obj/item/dnainjector/telemut(src)
	new /obj/item/dnainjector/runfast(src)
	new /obj/item/dnainjector/insulation(src)

/obj/item/storage/box/syndie_kit/stungloves
	name = "stungloves kit"
	desc = "Коробка, содержащая оглушающие перчатки и аккумулятор."

/obj/item/storage/box/syndie_kit/stungloves/get_ru_names()
	return alist(
		NOMINATIVE = "набор оглушающих перчаток",
		GENITIVE = "набора оглушающих перчаток",
		DATIVE = "набору оглушающих перчаток",
		ACCUSATIVE = "набор оглушающих перчаток",
		INSTRUMENTAL = "набором оглушающих перчаток",
		PREPOSITIONAL = "наборе оглушающих перчаток",
	)

/obj/item/storage/box/syndie_kit/stungloves/populate_contents()
	new /obj/item/clothing/gloves/color/yellow/stun(src)
	new /obj/item/stock_parts/cell/high/plus(src)
	new /obj/item/toy/crayon/white(src)
	new /obj/item/toy/crayon/yellow(src)
	new /obj/item/toy/crayon/rainbow(src)

/obj/item/storage/box/syndie_kit/cyborg_maint
	name = "cyborg repair kit"
	desc = "Коробка, содержащая всё необходимое для ремонта робота, а также подробную инструкцию по эксплуатации."

/obj/item/storage/box/syndie_kit/cyborg_maint/get_ru_names()
	return alist(
		NOMINATIVE = "набор для починки роботов",
		GENITIVE = "набора для починки роботов",
		DATIVE = "набору для починки роботов",
		ACCUSATIVE = "набор для починки роботов",
		INSTRUMENTAL = "набором для починки роботов",
		PREPOSITIONAL = "наборе для починки роботов",
	)

/obj/item/storage/box/syndie_kit/cyborg_maint/populate_contents()
	new /obj/item/robot_parts/robot_component/armour(src)
	new /obj/item/robot_parts/robot_component/actuator(src)
	new /obj/item/robot_parts/robot_component/radio(src)
	new /obj/item/robot_parts/robot_component/binary_communication_device(src)
	new /obj/item/robot_parts/robot_component/camera(src)
	new /obj/item/robot_parts/robot_component/diagnosis_unit(src)
	new /obj/item/stack/nanopaste(src)
	new /obj/item/stack/nanopaste(src)
	new /obj/item/stack/nanopaste(src)
	new /obj/item/encryptionkey/syndicate(src)
	new /obj/item/robotanalyzer(src)
	var/obj/item/paper/P = new (src)
	P.name = "Cyborg Repair Instruction" // The instructions need to be revised.
	P.info = {"
<font face="Verdana" color=black></font><font face="Verdana" color=black><center><b>Краткая инструкция по пончинке роботов</b><hr></center><br><br>

<font size = "4">1. Возьмите Cyborg Analyzer, проведите им по роботу.<br>
2. Запомните сломанные компоненты, которые вывел Cyborg Analyzer.<br>
3. Если робот закрыт (будет визуально заметно), то попросите его открыться. Если он уничтожен — проведите ЕМАГом для открытия.<br>
4. Монтировкой откройте крышку робота.<br>
5. Руками вытащите батарейку у робота.<br>
6. Монтировкой снимите сломанные компоненты из пункта 2.<br>
7. Вставьте новые компоненты в робота.<br>
8. Вставьте батарейку в робота.<br>
9. Закройте крышку робота монтировкой.<br>
10. Залейте нанопастой поврежденные части робота.<br>
11. Готово. робот снова функционирует.<br>
<br><br><br>
	"}

/obj/item/storage/box/syndie_kit/chameleon_counter
	name = "chameleon counterfeiter kit"
	desc = "Коробка, содержащая 3 фальсификатора \"Хамелеон\"."

/obj/item/storage/box/syndie_kit/chameleon_counter/get_ru_names()
	return alist(
		NOMINATIVE = "набор фальсификаторов \"Хамелеон\"",
		GENITIVE = "набора фальсификаторов \"Хамелеон\"",
		DATIVE = "набору фальсификаторов \"Хамелеон\"",
		ACCUSATIVE = "набор фальсификаторов \"Хамелеон\"",
		INSTRUMENTAL = "набором фальсификаторов \"Хамелеон\"",
		PREPOSITIONAL = "наборе фальсификаторов \"Хамелеон\"",
	)

/obj/item/storage/box/syndie_kit/chameleon_counter/populate_contents()
	new /obj/item/chameleon_counterfeiter(src)
	new /obj/item/chameleon_counterfeiter(src)
	new /obj/item/chameleon_counterfeiter(src)

/obj/item/storage/box/syndie_kit/midichlorian
	name = "Набор мидихлориан"
	desc = "Коробка, содержащая инъектор мидихлориан и энергетический меч."

/obj/item/storage/box/syndie_kit/midichlorian/populate_contents()
	new /obj/item/melee/energy/sword/saber(src)
	new /obj/item/midichlorian_injector(src)

/obj/item/storage/box/syndie_kit/pistol_ammo
	name = "10mm ammunition kit"
	desc = "Коробка, содержащая 2 магазина патронов калибра 10 мм."

/obj/item/storage/box/syndie_kit/pistol_ammo/get_ru_names()
	return alist(
		NOMINATIVE = "набор патронов калибра 10 мм",
		GENITIVE = "набора патронов калибра 10 мм",
		DATIVE = "набору патронов калибра 10 мм",
		ACCUSATIVE = "набор патронов калибра 10 мм",
		INSTRUMENTAL = "набором патронов калибра 10 мм",
		PREPOSITIONAL = "наборе патронов калибра 10 мм",
	)

/obj/item/storage/box/syndie_kit/pistol_ammo/populate_contents()
	new /obj/item/ammo_box/magazine/m10mm(src)
	new /obj/item/ammo_box/magazine/m10mm(src)

/obj/item/storage/box/syndie_kit/revolver_ammo
	name = ".357 ammunition kit"
	desc = "Коробка, содержащая 2 сменных барабана патронов .357 калибра."

/obj/item/storage/box/syndie_kit/revolver_ammo/get_ru_names()
	return alist(
		NOMINATIVE = "набор патронов .357 калибра",
		GENITIVE = "набора патронов .357 калибра",
		DATIVE = "набору патронов .357 калибра",
		ACCUSATIVE = "набор патронов .357 калибра",
		INSTRUMENTAL = "набором патронов .357 калибра",
		PREPOSITIONAL = "наборе патронов .357 калибра",
	)

/obj/item/storage/box/syndie_kit/revolver_ammo/populate_contents()
	new /obj/item/ammo_box/speedloader/a357(src)
	new /obj/item/ammo_box/speedloader/a357(src)

/obj/item/storage/box/syndie_kit/dangertray
	name = "danger tray pack"
	desc = "Коробка, содержащая 3 острых металлических подноса."
	can_hold = list(/obj/item/storage/bag/tray/danger)
	max_combined_w_class = 3
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/dangertray/get_ru_names()
	return alist(
		NOMINATIVE = "набор особо острых подносов",
		GENITIVE = "набора особо острых подносов",
		DATIVE = "набору особо острых подносов",
		ACCUSATIVE = "набор особо острых подносов",
		INSTRUMENTAL = "набором особо острых подносов",
		PREPOSITIONAL = "наборе особо острых подносов",
	)

/obj/item/storage/box/syndie_kit/dangertray/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/storage/bag/tray/danger(src)

/obj/item/storage/box/syndie_kit/mr_chang_technique
	name = "Mr. Chang's aggressive marketing technique"
	desc = "Коробка с товарами, предназначенными для увеличения прибыли через агрессивный маркетинг. Предоставлена корпорацией Мистера Чанга."
	icon_state = "box_chang"
	item_state = "chang"

/obj/item/storage/box/syndie_kit/mr_chang_technique/get_ru_names()
	return alist(
		NOMINATIVE = "набор агрессивной маркетинговой техники Мистера Чанга",
		GENITIVE = "набора агрессивной маркетинговой техники Мистера Чанга",
		DATIVE = "набору агрессивной маркетинговой техники Мистера Чанга",
		ACCUSATIVE = "набор агрессивной маркетинговой техники Мистера Чанга",
		INSTRUMENTAL = "набором агрессивной маркетинговой техники Мистера Чанга",
		PREPOSITIONAL = "наборе агрессивной маркетинговой техники Мистера Чанга",
	)

/obj/item/storage/box/syndie_kit/mr_chang_technique/populate_contents()
	new /obj/item/mr_chang_technique(src)
	new /obj/item/clothing/suit/mr_chang_coat(src)
	new /obj/item/clothing/shoes/mr_chang_sandals(src)
	new /obj/item/clothing/head/mr_chang_band(src)

/obj/item/storage/box/syndie_kit/bowman_conversion_kit
	name = "bowman headset conversion kit"
	desc = "В комплект входят гарнитура, которая обеспечивает защиту от громких звуков, а также ключ-шифратор \"Синдиката\"."

/obj/item/storage/box/syndie_kit/bowman_conversion_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор гарнитуры с ключом-шифратором \"Синдиката\"",
		GENITIVE = "набора гарнитуры с ключом-шифратором \"Синдиката\"",
		DATIVE = "набору гарнитуры с ключом-шифратором \"Синдиката\"",
		ACCUSATIVE = "набор гарнитуры с ключом-шифратором \"Синдиката\"",
		INSTRUMENTAL = "набором гарнитуры с ключом-шифратором \"Синдиката\"",
		PREPOSITIONAL = "наборе гарнитуры с ключом-шифратором \"Синдиката\"",
	)

/obj/item/storage/box/syndie_kit/bowman_conversion_kit/populate_contents()
	new /obj/item/encryptionkey/syndicate(src)
	new /obj/item/bowman_conversion_tool(src)

/obj/item/storage/box/syndie_kit/commando_kit
	name = "knife fight kit"
	desc = "Коробка, наполненная ароматами пороха, напалма и дешёвого виски, хранит в себе всё необходимое для выживания в суровых условиях."
	icon_state = "commando_kit"
	item_state = "green"

/obj/item/storage/box/syndie_kit/commando_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор для ножевого боя",
		GENITIVE = "набора для ножевого боя",
		DATIVE = "набору для ножевого боя",
		ACCUSATIVE = "набор для ножевого боя",
		INSTRUMENTAL = "набором для ножевого боя",
		PREPOSITIONAL = "наборе для ножевого боя",
	)

/obj/item/storage/box/syndie_kit/commando_kit/populate_contents()
	new /obj/item/throwing_manual(src)
	new /obj/item/clothing/under/pants/camo/commando(src)
	new /obj/item/clothing/shoes/combat/commando(src)
	new /obj/item/clothing/head/commando(src)
	new /obj/item/poster/commando(src)
	new /obj/item/kitchen/knife/combat(src)
	new /obj/item/kitchen/knife/combat(src)
	new /obj/item/clothing/accessory/holster/knives(src)
	new /obj/item/storage/box/syndie_kit/knives_kit(src)

/obj/item/storage/box/syndie_kit/knives_kit
	name = "throwing knives kit"
	desc = "Коробка, содержащая 7 метательных ножей."

/obj/item/storage/box/syndie_kit/knives_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор метательных ножей",
		GENITIVE = "набора метательных ножей",
		DATIVE = "набору метательных ножей",
		ACCUSATIVE = "набор метательных ножей",
		INSTRUMENTAL = "набором метательных ножей",
		PREPOSITIONAL = "наборе метательных ножей",
	)

/obj/item/storage/box/syndie_kit/knives_kit/populate_contents()
	for(var/i in 1 to 7)
		new /obj/item/kitchen/knife/combat/throwing(src)

/obj/item/storage/box/syndie_kit/blackops_kit
	name = "black ops kit"
	desc = "Коробка, содержащая одежду, предназначенную для проведения опасных секретных операций."

/obj/item/storage/box/syndie_kit/blackops_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор для секретных операций",
		GENITIVE = "набора для секретных операций",
		DATIVE = "набору для секретных операций",
		ACCUSATIVE = "набор для секретных операций",
		INSTRUMENTAL = "набором для секретных операций",
		PREPOSITIONAL = "наборе для секретных операций",
	)

/obj/item/storage/box/syndie_kit/blackops_kit/populate_contents()
	new /obj/item/clothing/under/syndicate/blackops(src)
	new /obj/item/clothing/gloves/combat(src)
	new /obj/item/clothing/shoes/combat(src)
	new /obj/item/clothing/suit/armor/vest(src)
	new /obj/item/clothing/glasses/night(src)
	new /obj/item/clothing/accessory/storage/webbing(src)
	new /obj/item/storage/belt/military/assault(src)
	new /obj/item/clothing/mask/balaclava(src)

/obj/item/storage/box/syndie_kit/combat_baking
	name = "combat bakery kit"
	desc = "Коробка, содержащая оружие, изготовленное из выпечки!"

/obj/item/storage/box/syndie_kit/combat_baking/get_ru_names()
	return alist(
		NOMINATIVE = "набор боевого пекаря",
		GENITIVE = "набора боевого пекаря",
		DATIVE = "набору боевого пекаря",
		ACCUSATIVE = "набор боевого пекаря",
		INSTRUMENTAL = "набором боевого пекаря",
		PREPOSITIONAL = "наборе боевого пекаря",
	)

/obj/item/storage/box/syndie_kit/combat_baking/populate_contents()
	new /obj/item/reagent_containers/food/snacks/baguette/combat(src)
	new /obj/item/reagent_containers/food/snacks/croissant/throwing(src)
	new /obj/item/reagent_containers/food/snacks/croissant/throwing(src)
	new /obj/item/book/granter/crafting_recipe/combat_baking(src)

/obj/item/storage/box/syndie_kit/ghostface_kit
	name = "Ghostface kit"
	desc = "Коробка, содержащая костюм и маску \"Гоустфейс\"."

/obj/item/storage/box/syndie_kit/ghostface_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Гоустфейс\"",
		GENITIVE = "набора \"Гоустфейс\"",
		DATIVE = "набору \"Гоустфейс\"",
		ACCUSATIVE = "набор \"Гоустфейс\"",
		INSTRUMENTAL = "набором \"Гоустфейс\"",
		PREPOSITIONAL = "наборе \"Гоустфейс\"",
	)

/obj/item/storage/box/syndie_kit/ghostface_kit/populate_contents()
	new /obj/item/clothing/suit/hooded/ghostfacesuit/true(src)
	new /obj/item/clothing/mask/gas/ghostface/true(src)
	new /obj/item/kitchen/knife/ghostface_knife(src)

/obj/item/storage/box/syndie_kit/devil_ghostface_kit
	name = "Devil Ghostface kit"
	desc = "Коробка, содержащая костюм и маску \"Гоустфейс\"."

/obj/item/storage/box/syndie_kit/devil_ghostface_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Дьявольский Гоустфейс\"",
		GENITIVE = "набора \"Дьявольский Гоустфейс\"",
		DATIVE = "набору \"Дьявольский Гоустфейс\"",
		ACCUSATIVE = "набор \"Дьявольский Гоустфейс\"",
		INSTRUMENTAL = "набором \"Дьявольский Гоустфейс\"",
		PREPOSITIONAL = "наборе \"Дьявольский Гоустфейс\"",
	)

/obj/item/storage/box/syndie_kit/devil_ghostface_kit/populate_contents()
	new /obj/item/clothing/suit/hooded/ghostfacesuit/devil/true(src)
	new /obj/item/clothing/mask/gas/ghostface/true/devil(src)
	new /obj/item/kitchen/knife/ghostface_knife/devil(src)

/obj/item/storage/box/syndie_kit/gun_mods
	name = "gun upgrade kit"
	desc = "Коробка, содержащая различные модуля для улучшения оружия."
	icon_state = "box_attachments"
	item_state = "box_gun_mods"

/obj/item/storage/box/syndie_kit/gun_mods/get_ru_names()
	return alist(
		NOMINATIVE = "набор оружейных модулей",
		GENITIVE = "набора оружейных модулей",
		DATIVE = "набору оружейных модулей",
		ACCUSATIVE = "набор оружейных модулей",
		INSTRUMENTAL = "набором оружейных модулей",
		PREPOSITIONAL = "наборе оружейных модулей",
	)

/obj/item/storage/box/syndie_kit/gun_mods/populate_contents()
	new /obj/item/gun_module/muzzle/suppressor(src)
	new /obj/item/gun_module/muzzle/compensator(src)
	new /obj/item/gun_module/rail/scope/collimator/pistol(src)
	new /obj/item/gun_module/rail/scope/collimator(src)
	new /obj/item/gun_module/rail/scope/x4(src)
	new /obj/item/gun_module/under/hand/simple(src)
	new /obj/item/gun_module/under/hand/angle(src)
	new /obj/item/gun_module/under/laser/point(src)

/obj/item/storage/box/syndie_kit/gun_mods/super/populate_contents()
	. = ..()
	new /obj/item/gun_module/under/flashlight/pistol(src)
	new /obj/item/gun_module/under/flashlight/rifle(src)
	new /obj/item/gun_module/rail/hud/medical(src)
	new /obj/item/gun_module/rail/hud/security(src)
	new /obj/item/gun_module/rail/scope/x16(src)
	new /obj/item/gun_module/rail/scope/x8(src)
	new /obj/item/gun_module/under/laser/point(src)

/obj/item/storage/box/syndie_kit/compact_sniper
	name = "compact sniper rifle kit"
	desc = "Коробка, содержащая компактную снайперскую винтовку \"Bubz Mini\", дополнительный магазин, и коробку патронов."

/obj/item/storage/box/syndie_kit/compact_sniper/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Компактная снайперская винтовка\"",
		GENITIVE = "набора \"Компактная снайперская винтовка\"",
		DATIVE = "набору \"Компактная снайперская винтовка\"",
		ACCUSATIVE = "набор \"Компактная снайперская винтовка\"",
		INSTRUMENTAL = "набором \"Компактная снайперская винтовка\"",
		PREPOSITIONAL = "наборе \"Компактная снайперская винтовка\"",
	)

/obj/item/storage/box/syndie_kit/compact_sniper/populate_contents()
	new /obj/item/gun/projectile/automatic/sniper_rifle/compact(src)
	new /obj/item/ammo_box/magazine/sniper_rounds/compact(src)
	new /obj/item/ammo_box/sniper_rounds_compact(src)

/obj/item/storage/box/syndie_kit/revolver
	name = "revolver ocelot kit"
	desc = "Коробка, содержащая револьвер и три сменных барабана .357 калибра."

/obj/item/storage/box/syndie_kit/revolver/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Револьвер Оцелот\"",
		GENITIVE = "набора \"Револьвер Оцелот\"",
		DATIVE = "набору \"Револьвер Оцелот\"",
		ACCUSATIVE = "набор \"Револьвер Оцелот\"",
		INSTRUMENTAL = "набором \"Револьвер Оцелот\"",
		PREPOSITIONAL = "наборе \"Револьвер Оцелот\"",
	)

/obj/item/storage/box/syndie_kit/revolver/populate_contents()
	new /obj/item/gun/projectile/revolver(src)
	new /obj/item/ammo_box/speedloader/a357(src)
	new /obj/item/ammo_box/speedloader/a357(src)
	new /obj/item/ammo_box/speedloader/a357(src)

/obj/item/storage/box/syndie_kit/desert_eagle
	name = "desert eagle kit"
	desc = "Коробка, содержащая \"Пустынный Орёл\", три дополнительных магазина, и две коробки с патронами калибра .50AE."

/obj/item/storage/box/syndie_kit/desert_eagle/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Пустынный Орёл\"",
		GENITIVE = "набора \"Пустынный Орёл\"",
		DATIVE = "набору \"Пустынный Орёл\"",
		ACCUSATIVE = "набор \"Пустынный Орёл\"",
		INSTRUMENTAL = "набором \"Пустынный Орёл\"",
		PREPOSITIONAL = "наборе \"Пустынный Орёл\"",
	)

/obj/item/storage/box/syndie_kit/desert_eagle/populate_contents()
	new	/obj/item/gun/projectile/automatic/pistol/deagle(src)
	new /obj/item/ammo_box/magazine/m50(src)
	new /obj/item/ammo_box/magazine/m50(src)
	new /obj/item/ammo_box/magazine/m50(src)
	new /obj/item/ammo_box/m50(src)
	new /obj/item/ammo_box/m50(src)

/obj/item/storage/box/syndie_kit/stechkin_pistol
	name = "stechkin pistol kit"
	desc = "Коробка, содержащая пистолет \"FK-69 Стечкин\", и три дополнительных магазина."

/obj/item/storage/box/syndie_kit/stechkin_pistol/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"FK-69 Стечкин\"",
		GENITIVE = "набора \"FK-69 Стечкин\"",
		DATIVE = "набору \"FK-69 Стечкин\"",
		ACCUSATIVE = "набор \"FK-69 Стечкин\"",
		INSTRUMENTAL = "набором \"FK-69 Стечкин\"",
		PREPOSITIONAL = "наборе \"FK-69 Стечкин\"",
	)

/obj/item/storage/box/syndie_kit/stechkin_pistol/populate_contents()
	new	/obj/item/gun/projectile/automatic/pistol/stechkin(src)
	new /obj/item/ammo_box/magazine/m10mm(src)
	new /obj/item/ammo_box/magazine/m10mm(src)
	new /obj/item/ammo_box/magazine/m10mm(src)

/obj/item/storage/box/syndie_kit/tarkov_injectors
	name = "Tarkov injectors kit"
	desc = "Коробка с набором инъекторов и стимуляторов Terra Group Labs."
	storage_slots = 15
	max_combined_w_class = 30

/obj/item/storage/box/syndie_kit/tarkov_injectors/get_ru_names()
	return alist(
		NOMINATIVE = "набор инъекторов Таркова",
		GENITIVE = "набора инъекторов Таркова",
		DATIVE = "набору инъекторов Таркова",
		ACCUSATIVE = "набор инъекторов Таркова",
		INSTRUMENTAL = "набором инъекторов Таркова",
		PREPOSITIONAL = "наборе инъекторов Таркова",
	)

/obj/item/storage/box/syndie_kit/tarkov_injectors/populate_contents()
	var/static/list/injector_types = list(
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/l1,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/adrenaline,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine,
		/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m,
	)
	var/list/remaining_types = list()
	var/spawned_count = 0
	for(var/injector_type in injector_types)
		if(prob(50))
			new injector_type(src)
			spawned_count++
		else
			remaining_types += injector_type
	while(spawned_count < 8 && length(remaining_types))
		var/spawned_type = pick_n_take(remaining_types)
		new spawned_type(src)
		spawned_count++

/obj/item/storage/box/syndie_kit/kedr_kit
	name = "smg K-45 kit"
	desc = "Коробка, содержащая пистолет-пулемет K-45, глушитель и четыре дополнительных магазина."

/obj/item/storage/box/syndie_kit/kedr_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор пистолета-пулемёта K-45",
		GENITIVE = "набора пистолета-пулемёта K-45",
		DATIVE = "набору пистолета-пулемёта K-45",
		ACCUSATIVE = "набор пистолета-пулемёта K-45",
		INSTRUMENTAL = "набором пистолета-пулемёта K-45",
		PREPOSITIONAL = "наборе пистолета-пулемёта K-45",
	)

/obj/item/storage/box/syndie_kit/kedr_kit/populate_contents()
	new	/obj/item/gun/projectile/automatic/smg/kedr(src)
	new /obj/item/gun_module/muzzle/suppressor(src)
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)

/obj/item/storage/box/syndie_kit/kedr_ammo
	name = "ammunition for smg K-45"
	desc = "Коробка, содержащая четыре заряженных магазина для пистолет-пулемет K-45."

/obj/item/storage/box/syndie_kit/kedr_ammo/get_ru_names()
	return alist(
		NOMINATIVE = "боеприпасы для пистолета-пулемёта K-45",
		GENITIVE = "боеприпасов для пистолета-пулемёта K-45",
		DATIVE = "боеприпасам для пистолета-пулемёта K-45",
		ACCUSATIVE = "боеприпасы для пистолета-пулемёта K-45",
		INSTRUMENTAL = "боеприпасами для пистолета-пулемёта K-45",
		PREPOSITIONAL = "боеприпасах для пистолета-пулемёта K-45",
	)

/obj/item/storage/box/syndie_kit/kedr_ammo/populate_contents()
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)
	new /obj/item/ammo_box/magazine/kedr(src)

/obj/item/storage/box/syndie_kit/rsh12_revolver
	name = "RSh-12 revolver kit"
	desc = "Коробка, содержащая револьвер \"РШ-12\", и три пачки патронов калибра 12.7х55."

/obj/item/storage/box/syndie_kit/rsh12_revolver/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"РШ-12\"",
		GENITIVE = "набора \"РШ-12\"",
		DATIVE = "набору \"РШ-12\"",
		ACCUSATIVE = "набор \"РШ-12\"",
		INSTRUMENTAL = "набором \"РШ-12\"",
		PREPOSITIONAL = "наборе \"РШ-12\"",
	)

/obj/item/storage/box/syndie_kit/rsh12_revolver/populate_contents()
	new	/obj/item/gun/projectile/revolver/rsh_12(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/item/storage/box/syndie_kit/combat_exoframe
	name = "combat exoframe kit"
	desc = "Коробка, содержащая боевой модуль экзоскелета и автоимплантер."
	max_w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/box/syndie_kit/combat_exoframe/get_ru_names()
	return alist(
		NOMINATIVE = "набор боевого экзоскелета",
		GENITIVE = "набора боевого экзоскелета",
		DATIVE = "набору боевого экзоскелета",
		ACCUSATIVE = "набор боевого экзоскелета",
		INSTRUMENTAL = "набором боевого экзоскелета",
		PREPOSITIONAL = "наборе боевого экзоскелета",
	)

/obj/item/storage/box/syndie_kit/combat_exoframe/populate_contents()
	new /obj/item/organ/internal/cyberimp/chest/exoframe/combat(src)
	new /obj/item/autoimplanter/oneuse(src)

/obj/item/storage/box/syndie_kit/agent_base_kit
	name = "agent base kit"
	desc = "Набор, содержащий минимальный комплект снаряжения для выполнения задач."
	var/static/list/possible_kits = list(
		/obj/item/storage/box/syndie_kit/scarecrow,
		/obj/item/storage/box/syndie_kit/chameleon_base,
		/obj/item/storage/belt/grenade/grenadier,
		/obj/item/storage/box/syndie_kit/knife,
		/obj/item/storage/box/syndie_kit/slip,
	)

/obj/item/storage/box/syndie_kit/agent_base_kit/get_ru_names()
	return alist(
		NOMINATIVE = "базовый набор агента",
		GENITIVE = "базового набора агента",
		DATIVE = "базовому набору агента",
		ACCUSATIVE = "базовый набор агента",
		INSTRUMENTAL = "базовым набором агента",
		PREPOSITIONAL = "базовом наборе агента",
	)

/obj/item/storage/box/syndie_kit/agent_base_kit/populate_contents()
	. = ..()
	var/selected_type = pick(possible_kits)
	new selected_type(src)
	new /obj/item/clothing/glasses/sunglasses(src)
	for(var/i in 1 to 2)
		new /obj/item/stack/medical/ointment/advanced(src)
	for(var/i in 1 to 2)
		new /obj/item/stack/medical/bruise_pack/advanced(src)
	new /obj/item/stack/medical/bruise_pack/military(src)
	new /obj/item/storage/box/syndie_kit/bonerepair(src)


/obj/item/storage/box/syndie_kit/scarecrow
	name = "scarecrow kit"
	desc = "Компактный набор с пистолетом «Пугало» и снаряжением."

/obj/item/storage/box/syndie_kit/scarecrow/get_ru_names()
	return alist(
		NOMINATIVE = "набор «Пугало»",
		GENITIVE = "набора «Пугало»",
		DATIVE = "набору «Пугало»",
		ACCUSATIVE = "набор «Пугало»",
		INSTRUMENTAL = "набором «Пугало»",
		PREPOSITIONAL = "наборе «Пугало»",
	)

/obj/item/storage/box/syndie_kit/scarecrow/populate_contents()
	new /obj/item/gun/projectile/automatic/pistol/aps/scarecrow(src)
	for(var/i in 1 to 2)
		new /obj/item/ammo_box/magazine/m10mm(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/storage/belt/security/webbing/pouch/fast(src)


/obj/item/storage/box/syndie_kit/chameleon_base
	name = "chameleon kit"
	desc = "Набор маскировочной одежды и средств связи для оперативной работы."

/obj/item/storage/box/syndie_kit/chameleon_base/get_ru_names()
	return alist(
		NOMINATIVE = "набор «Хамелеон»",
		GENITIVE = "набора «Хамелеон»",
		DATIVE = "набору «Хамелеон»",
		ACCUSATIVE = "набор «Хамелеон»",
		INSTRUMENTAL = "набором «Хамелеон»",
		PREPOSITIONAL = "наборе «Хамелеон»",
	)

/obj/item/storage/box/syndie_kit/chameleon_base/populate_contents()
	new /obj/item/clothing/under/chameleon(src)
	new /obj/item/clothing/mask/chameleon(src)
	new /obj/item/clothing/head/chameleon(src)
	new /obj/item/clothing/shoes/chameleon(src)
	new /obj/item/clothing/suit/chameleon(src)
	new /obj/item/radio/headset/chameleon(src)
	new /obj/item/encryptionkey/syndicate(src)
	new /obj/item/card/id/syndicate(src)


/obj/item/storage/belt/grenade/grenadier
	name = "grenadier's belt"
	desc = "Пояс, набитый разнообразными гранатами для создания хаоса."

/obj/item/storage/belt/grenade/grenadier/get_ru_names()
	return alist(
		NOMINATIVE = "пояс «гренадера»",
		GENITIVE = "пояса «гренадера»",
		DATIVE = "поясу «гренадера»",
		ACCUSATIVE = "пояс «гренадера»",
		INSTRUMENTAL = "поясом «гренадера»",
		PREPOSITIONAL = "поясе «гренадера»",
	)

/obj/item/storage/belt/grenade/grenadier/populate_contents()
	for(var/i in 1 to 8)
		new /obj/item/grenade/smokebomb(src)
	for(var/i in 1 to 2)
		new /obj/item/grenade/gluon(src)
		new /obj/item/grenade/empgrenade(src)
		new /obj/item/grenade/chem_grenade/lube(src)
		new /obj/item/grenade/chem_grenade/metalfoam(src)


/obj/item/storage/box/syndie_kit/knife
	name = "knife kit"
	desc = "Набор для ближнего боя и стильной экипировки."

/obj/item/storage/box/syndie_kit/knife/get_ru_names()
	return alist(
		NOMINATIVE = "набор «нож»",
		GENITIVE = "набора «нож»",
		DATIVE = "набору «нож»",
		ACCUSATIVE = "набор «нож»",
		INSTRUMENTAL = "набором «нож»",
		PREPOSITIONAL = "наборе «нож»",
	)

/obj/item/storage/box/syndie_kit/knife/populate_contents()
	new /obj/item/kitchen/knife/combat(src)
	new /obj/item/clothing/accessory/holster/knives(src)
	new /obj/item/storage/fancy/cigarettes/cigpack_syndicate(src)
	new /obj/item/lighter/zippo/engraved(src)
	new /obj/item/clothing/shoes/combat(src)
	new /obj/item/clothing/gloves/combat(src)
	new /obj/item/clothing/under/syndicate(src)

/obj/item/storage/box/syndie_kit/slip
	name = "slip kit"
	desc = "Набор для создания максимально скользких ситуаций."

/obj/item/storage/box/syndie_kit/slip/get_ru_names()
	return alist(
		NOMINATIVE = "набор «Скольжение»",
		GENITIVE = "набора «Скольжение»",
		DATIVE = "набору «Скольжение»",
		ACCUSATIVE = "набор «Скольжение»",
		INSTRUMENTAL = "набором «Скольжение»",
		PREPOSITIONAL = "наборе «Скольжение»",
	)

/obj/item/storage/box/syndie_kit/slip/populate_contents()
	new /obj/item/clothing/shoes/chameleon/noslip(src)
	for(var/i in 1 to 5)
		new /obj/item/grenade/chem_grenade/cleaner(src)
	for(var/i in 1 to 5)
		new /obj/item/soap/syndie(src)
	for(var/i in 1 to 2)
		new /obj/item/grenade/clusterbuster/honk(src)

/obj/item/storage/box/syndie_kit/chemical_canister
	name = "\improper Chemical flamethrower canisters"

/obj/item/storage/box/syndie_kit/chemical_canister/populate_contents()
	new /obj/item/chemical_canister/extended/nuclear(src)
	new /obj/item/chemical_canister/extended/nuclear(src)
