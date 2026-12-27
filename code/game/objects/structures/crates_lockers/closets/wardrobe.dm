/obj/structure/closet/wardrobe
	name = "wardrobe"
	desc = "Шкафчик для хранения стандартной формы \"Нанотрейзен\"."

/obj/structure/closet/wardrobe/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для одежды",
		GENITIVE = "шкафчика для одежды",
		DATIVE = "шкафчику для одежды",
		ACCUSATIVE = "шкафчик для одежды",
		INSTRUMENTAL = "шкафчиком для одежды",
		PREPOSITIONAL = "шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/generic
	// Identical to the base wardrobe, aside from containing some stuff.

/obj/structure/closet/wardrobe/generic/populate_contents()
	new /obj/item/clothing/under/color/blue(src)
	new /obj/item/clothing/under/color/blue(src)
	new /obj/item/clothing/under/color/blue(src)
	new /obj/item/clothing/mask/bandana/blue(src)
	new /obj/item/clothing/mask/bandana/blue(src)
	new /obj/item/clothing/mask/bandana/blue(src)
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/clothing/shoes/color/brown(src)

/obj/structure/closet/wardrobe/red
	name = "security wardrobe"
	icon_state = "secward"

/obj/structure/closet/wardrobe/red/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы СБ",
		GENITIVE = "шкафчика для формы СБ",
		DATIVE = "шкафчику для формы СБ",
		ACCUSATIVE = "шкафчик для формы СБ",
		INSTRUMENTAL = "шкафчиком для формы СБ",
		PREPOSITIONAL = "шкафчике для формы СБ",
	)

/obj/structure/closet/wardrobe/red/populate_contents()
	new /obj/item/storage/backpack/duffel/security(src)
	new /obj/item/storage/backpack/duffel/security(src)
	new /obj/item/clothing/mask/bandana/red(src)
	new /obj/item/clothing/mask/bandana/red(src)
	new /obj/item/clothing/mask/bandana/red(src)
	new /obj/item/clothing/under/rank/security(src)
	new /obj/item/clothing/under/rank/security(src)
	new /obj/item/clothing/under/rank/security/formal(src)
	new /obj/item/clothing/under/rank/security/formal(src)
	new /obj/item/clothing/under/rank/security/formal(src)
	new /obj/item/clothing/under/rank/security/skirt(src)
	new /obj/item/clothing/under/rank/security/skirt(src)
	new /obj/item/clothing/shoes/jackboots(src)
	new /obj/item/clothing/shoes/jackboots(src)
	new /obj/item/clothing/shoes/jackboots/jacksandals(src)
	new /obj/item/clothing/shoes/jackboots/jacksandals(src)
	new /obj/item/clothing/shoes/jackboots/jacksandals(src)
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/clothing/head/beret/sec(src)
	new /obj/item/clothing/head/beret/sec(src)
	new /obj/item/clothing/head/beret/sec(src)
	new /obj/item/clothing/head/officer(src)
	new /obj/item/clothing/head/officer(src)
	new /obj/item/clothing/head/officer(src)

/obj/structure/closet/redcorp
	name = "corporate security wardrobe"
	custom_door_overlay = "red"

/obj/structure/closet/redcorp/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для корпоративной формы СБ",
		GENITIVE = "шкафчика для корпоративной формы СБ",
		DATIVE = "шкафчику для корпоративной формы СБ",
		ACCUSATIVE = "шкафчик для корпоративной формы СБ",
		INSTRUMENTAL = "шкафчиком для корпоративной формы СБ",
		PREPOSITIONAL = "шкафчике для корпоративной формы СБ",
	)

/obj/structure/closet/redcorp/populate_contents()
	new /obj/item/clothing/under/rank/security/corp(src)
	new /obj/item/clothing/under/rank/security/corp(src)
	new /obj/item/clothing/under/rank/security/corp(src)
	new /obj/item/clothing/head/soft/sec/corp(src)
	new /obj/item/clothing/head/soft/sec/corp(src)
	new /obj/item/clothing/head/soft/sec/corp(src)
	new /obj/item/clothing/head/beret/sec/black(src)
	new /obj/item/clothing/head/beret/sec/black(src)
	new /obj/item/clothing/head/beret/sec/black(src)

/obj/structure/closet/wardrobe/pink
	name = "pink wardrobe"
	custom_door_overlay = "pink"

/obj/structure/closet/wardrobe/pink/get_ru_names()
	return alist(
		NOMINATIVE = "розовый шкафчик для одежды",
		GENITIVE = "розового шкафчика для одежды",
		DATIVE = "розовому шкафчику для одежды",
		ACCUSATIVE = "розовый шкафчик для одежды",
		INSTRUMENTAL = "розовым шкафчиком для одежды",
		PREPOSITIONAL = "розовом шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/pink/populate_contents()
	new /obj/item/clothing/under/color/pink(src)
	new /obj/item/clothing/under/color/pink(src)
	new /obj/item/clothing/under/color/pink(src)
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/clothing/shoes/color/brown(src)

/obj/structure/closet/wardrobe/black
	name = "black wardrobe"
	custom_door_overlay = "black"

/obj/structure/closet/wardrobe/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный шкафчик для одежды",
		GENITIVE = "чёрного шкафчика для одежды",
		DATIVE = "чёрному шкафчику для одежды",
		ACCUSATIVE = "чёрный шкафчик для одежды",
		INSTRUMENTAL = "чёрным шкафчиком для одежды",
		PREPOSITIONAL = "чёрном шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/black/populate_contents()
	new /obj/item/clothing/under/color/black(src)
	new /obj/item/clothing/under/color/black(src)
	new /obj/item/clothing/under/color/black(src)
	if(prob(25))
		new /obj/item/clothing/suit/jacket/leather(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/head/that(src)
	new /obj/item/clothing/head/that(src)
	new /obj/item/clothing/head/that(src)
	new /obj/item/clothing/head/soft/black(src)
	new /obj/item/clothing/head/soft/black(src)
	new /obj/item/clothing/head/soft/black(src)

/obj/structure/closet/wardrobe/green
	name = "green wardrobe"
	custom_door_overlay = "green"

/obj/structure/closet/wardrobe/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный шкафчик для одежды",
		GENITIVE = "зелёного шкафчика для одежды",
		DATIVE = "зелёному шкафчику для одежды",
		ACCUSATIVE = "зелёный шкафчик для одежды",
		INSTRUMENTAL = "зелёным шкафчиком для одежды",
		PREPOSITIONAL = "зелёном шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/green/populate_contents()
	new /obj/item/clothing/under/color/green(src)
	new /obj/item/clothing/under/color/green(src)
	new /obj/item/clothing/under/color/green(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)

/obj/structure/closet/wardrobe/xenos
	name = "xenos wardrobe"
	custom_door_overlay = "green"

/obj/structure/closet/wardrobe/xenos/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для одежды ксеносов",
		GENITIVE = "шкафчика для одежды ксеносов",
		DATIVE = "шкафчику для одежды ксеносов",
		ACCUSATIVE = "шкафчик для одежды ксеносов",
		INSTRUMENTAL = "шкафчиком для одежды ксеносов",
		PREPOSITIONAL = "шкафчике для одежды ксеносов",
	)

/obj/structure/closet/wardrobe/xenos/populate_contents()
	new /obj/item/clothing/neck/mantle/unathi(src)
	new /obj/item/clothing/suit/unathi/robe(src)
	new /obj/item/clothing/shoes/sandal(src)
	new /obj/item/clothing/shoes/sandal(src)
	new /obj/item/clothing/shoes/sandal(src)
	new /obj/item/clothing/shoes/footwraps(src)
	new /obj/item/clothing/shoes/footwraps(src)
	new /obj/item/clothing/shoes/footwraps(src)

/obj/structure/closet/wardrobe/orange
	name = "prison wardrobe"
	desc = "Шкафчик для хранения установленной \"Нанотрейзен\" одежды заключённых."
	custom_door_overlay = "orange"

/obj/structure/closet/wardrobe/orange/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для одежды заключённых",
		GENITIVE = "шкафчика для одежды заключённых",
		DATIVE = "шкафчику для одежды заключённых",
		ACCUSATIVE = "шкафчик для одежды заключённых",
		INSTRUMENTAL = "шкафчиком для одежды заключённых",
		PREPOSITIONAL = "шкафчике для одежды заключённых",
	)

/obj/structure/closet/wardrobe/orange/populate_contents()
	new /obj/item/clothing/under/color/orange/prison(src)
	new /obj/item/clothing/under/color/orange/prison(src)
	new /obj/item/clothing/under/color/orange/prison(src)
	new /obj/item/clothing/shoes/color/orange/prison(src)
	new /obj/item/clothing/shoes/color/orange/prison(src)
	new /obj/item/clothing/shoes/color/orange/prison(src)

/obj/structure/closet/wardrobe/yellow
	name = "yellow wardrobe"
	custom_door_overlay = "yellow"

/obj/structure/closet/wardrobe/yellow/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтый шкафчик для одежды",
		GENITIVE = "жёлтого шкафчика для одежды",
		DATIVE = "жёлтому шкафчику для одежды",
		ACCUSATIVE = "жёлтый шкафчик для одежды",
		INSTRUMENTAL = "жёлтым шкафчиком для одежды",
		PREPOSITIONAL = "жёлтом шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/yellow/populate_contents()
	new /obj/item/clothing/under/color/yellow(src)
	new /obj/item/clothing/under/color/yellow(src)
	new /obj/item/clothing/under/color/yellow(src)
	new /obj/item/clothing/shoes/color/orange(src)
	new /obj/item/clothing/shoes/color/orange(src)
	new /obj/item/clothing/shoes/color/orange(src)

/obj/structure/closet/wardrobe/atmospherics_yellow
	name = "atmospherics wardrobe"
	custom_door_overlay = "atmostech"

/obj/structure/closet/wardrobe/atmospherics_yellow/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы атмосферных специалистов",
		GENITIVE = "шкафчика для формы атмосферных специалистов",
		DATIVE = "шкафчику для формы атмосферных специалистов",
		ACCUSATIVE = "шкафчик для формы атмосферных специалистов",
		INSTRUMENTAL = "шкафчиком для формы атмосферных специалистов",
		PREPOSITIONAL = "шкафчике для формы атмосферных специалистов",
	)

/obj/structure/closet/wardrobe/atmospherics_yellow/populate_contents()
	new /obj/item/clothing/under/rank/atmospheric_technician(src)
	new /obj/item/clothing/under/rank/atmospheric_technician(src)
	new /obj/item/clothing/under/rank/atmospheric_technician(src)
	new /obj/item/clothing/under/rank/atmospheric_technician/skirt(src)
	new /obj/item/clothing/under/rank/atmospheric_technician/skirt(src)
	new /obj/item/clothing/under/rank/atmospheric_technician/skirt(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/head/hardhat/red(src)
	new /obj/item/clothing/head/hardhat/red(src)
	new /obj/item/clothing/head/hardhat/red(src)
	new /obj/item/clothing/head/beret/atmos(src)
	new /obj/item/clothing/head/beret/atmos(src)
	new /obj/item/clothing/head/beret/atmos(src)

/obj/structure/closet/wardrobe/engineering_yellow
	name = "engineering wardrobe"
	custom_door_overlay = "engineer"

/obj/structure/closet/wardrobe/engineering_yellow/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для инженерной формы",
		GENITIVE = "шкафчика для инженерной формы",
		DATIVE = "шкафчику для инженерной формы",
		ACCUSATIVE = "шкафчик для инженерной формы",
		INSTRUMENTAL = "шкафчиком для инженерной формы",
		PREPOSITIONAL = "шкафчике для инженерной формы",
	)

/obj/structure/closet/wardrobe/engineering_yellow/populate_contents()
	new /obj/item/clothing/under/rank/engineer(src)
	new /obj/item/clothing/under/rank/engineer(src)
	new /obj/item/clothing/under/rank/engineer(src)
	new /obj/item/clothing/under/rank/engineer/skirt(src)
	new /obj/item/clothing/under/rank/engineer/skirt(src)
	new /obj/item/clothing/under/rank/engineer/skirt(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/head/hardhat(src)
	new /obj/item/clothing/head/hardhat(src)
	new /obj/item/clothing/head/hardhat(src)
	new /obj/item/clothing/head/beret/eng(src)
	new /obj/item/clothing/head/beret/eng(src)
	new /obj/item/clothing/head/beret/eng(src)

/obj/structure/closet/wardrobe/trainee_yellow
	name = "trainee wardrobe"
	custom_door_overlay = "engineer"

/obj/structure/closet/wardrobe/trainee_yellow/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы инженеров-стажёров",
		GENITIVE = "шкафчика для формы инженеров-стажёров",
		DATIVE = "шкафчику для формы инженеров-стажёров",
		ACCUSATIVE = "шкафчик для формы инженеров-стажёров",
		INSTRUMENTAL = "шкафчиком для формы инженеров-стажёров",
		PREPOSITIONAL = "шкафчике для формы инженеров-стажёров",
	)

/obj/structure/closet/wardrobe/trainee_yellow/populate_contents()
	new /obj/item/clothing/under/rank/engineer(src)
	new /obj/item/clothing/under/rank/engineer(src)
	new /obj/item/clothing/under/rank/engineer/skirt(src)
	new /obj/item/clothing/under/rank/engineer/skirt(src)
	new /obj/item/clothing/under/rank/engineer/trainee/assistant(src)
	new /obj/item/clothing/under/rank/engineer/trainee/assistant(src)
	new /obj/item/clothing/under/rank/engineer/trainee/assistant/skirt(src)
	new /obj/item/clothing/under/rank/engineer/trainee/assistant/skirt(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/suit/storage/hazardvest(src)
	new /obj/item/clothing/head/hardhat/orange(src)
	new /obj/item/clothing/head/hardhat/orange(src)
	new /obj/item/clothing/head/hardhat/orange(src)
	new /obj/item/clothing/head/hardhat/orange(src)
	new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/storage/backpack/satchel_eng(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)
	new /obj/item/clothing/shoes/workboots(src)

/obj/structure/closet/wardrobe/white
	name = "white wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/white/get_ru_names()
	return alist(
		NOMINATIVE = "белый шкафчик для одежды",
		GENITIVE = "белого шкафчика для одежды",
		DATIVE = "белому шкафчику для одежды",
		ACCUSATIVE = "белый шкафчик для одежды",
		INSTRUMENTAL = "белым шкафчиком для одежды",
		PREPOSITIONAL = "белом шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/white/populate_contents()
	new /obj/item/clothing/under/color/white(src)
	new /obj/item/clothing/under/color/white(src)
	new /obj/item/clothing/under/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)

/obj/structure/closet/wardrobe/medical_white
	name = "medical doctor's wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/medical_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы врачей",
		GENITIVE = "шкафчика для формы врачей",
		DATIVE = "шкафчику для формы врачей",
		ACCUSATIVE = "шкафчик для формы врачей",
		INSTRUMENTAL = "шкафчиком для формы врачей",
		PREPOSITIONAL = "шкафчике для формы врачей",
	)

/obj/structure/closet/wardrobe/medical_white/populate_contents()
	new /obj/item/clothing/under/rank/nursesuit (src)
	new /obj/item/clothing/head/nursehat (src)
	new /obj/item/clothing/under/rank/nurse(src)
	new /obj/item/clothing/under/rank/orderly(src)
	new /obj/item/clothing/suit/storage/fr_jacket(src)
	new /obj/item/clothing/suit/storage/fr_jacket(src)
	new /obj/item/clothing/suit/storage/fr_jacket(src)
	new /obj/item/clothing/under/rank/medical/blue(src)
	new /obj/item/clothing/head/surgery/blue(src)
	new /obj/item/clothing/under/rank/medical/green(src)
	new /obj/item/clothing/head/surgery/green(src)
	new /obj/item/clothing/under/rank/medical/purple(src)
	new /obj/item/clothing/under/rank/medical/skirt(src)
	new /obj/item/clothing/under/rank/medical/skirt(src)
	new /obj/item/clothing/head/surgery/purple(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/under/rank/medical/intern(src)
	new /obj/item/clothing/under/rank/medical/intern(src)
	new /obj/item/clothing/under/rank/medical/intern/skirt(src)
	new /obj/item/clothing/under/rank/medical/intern/skirt(src)

/obj/structure/closet/wardrobe/pjs
	name = "Pajama wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/pjs/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для пижам",
		GENITIVE = "шкафчика для пижам",
		DATIVE = "шкафчику для пижам",
		ACCUSATIVE = "шкафчик для пижам",
		INSTRUMENTAL = "шкафчиком для пижам",
		PREPOSITIONAL = "шкафчике для пижам",
	)

/obj/structure/closet/wardrobe/pjs/populate_contents()
	new /obj/item/clothing/under/pj/red(src)
	new /obj/item/clothing/under/pj/red(src)
	new /obj/item/clothing/under/pj/blue(src)
	new /obj/item/clothing/under/pj/blue(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/slippers(src)
	new /obj/item/clothing/shoes/slippers(src)

/obj/structure/closet/wardrobe/toxins_white
	name = "toxins wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/toxins_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы отдела токсинов",
		GENITIVE = "шкафчика для формы отдела токсинов",
		DATIVE = "шкафчику для формы отдела токсинов",
		ACCUSATIVE = "шкафчик для формы отдела токсинов",
		INSTRUMENTAL = "шкафчиком для формы отдела токсинов",
		PREPOSITIONAL = "шкафчике для формы отдела токсинов",
	)

/obj/structure/closet/wardrobe/toxins_white/populate_contents()
	new /obj/item/clothing/under/rank/scientist(src)
	new /obj/item/clothing/under/rank/scientist(src)
	new /obj/item/clothing/under/rank/scientist(src)
	new /obj/item/clothing/under/rank/scientist/skirt(src)
	new /obj/item/clothing/under/rank/scientist/skirt(src)
	new /obj/item/clothing/under/rank/scientist/skirt(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/slippers
	new /obj/item/clothing/shoes/slippers
	new /obj/item/clothing/shoes/slippers

/obj/structure/closet/wardrobe/student
	name = "students wardrobe"
	custom_door_overlay = "pink"

/obj/structure/closet/wardrobe/student/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы учёных-студентов",
		GENITIVE = "шкафчика для формы учёных-студентов",
		DATIVE = "шкафчику для формы учёных-студентов",
		ACCUSATIVE = "шкафчик для формы учёных-студентов",
		INSTRUMENTAL = "шкафчиком для формы учёных-студентов",
		PREPOSITIONAL = "шкафчике для формы учёных-студентов",
	)

/obj/structure/closet/wardrobe/student/populate_contents()
	new /obj/item/clothing/under/rank/scientist/student(src)
	new /obj/item/clothing/under/rank/scientist/student(src)
	new /obj/item/clothing/under/rank/scientist/student/skirt(src)
	new /obj/item/clothing/under/rank/scientist/student/skirt(src)
	new /obj/item/clothing/under/rank/scientist/student/assistant(src)
	new /obj/item/clothing/under/rank/scientist/student/assistant(src)
	new /obj/item/clothing/under/rank/scientist/student/assistant/skirt(src)
	new /obj/item/clothing/under/rank/scientist/student/assistant/skirt(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/storage/backpack/satchel_tox(src)
	new /obj/item/storage/backpack/satchel_tox(src)
	new /obj/item/storage/backpack/satchel_tox(src)
	new /obj/item/storage/backpack/satchel_tox(src)

/obj/structure/closet/wardrobe/robotics_black
	name = "robotics wardrobe"
	icon_state = "robo"

/obj/structure/closet/wardrobe/robotics_black/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы робототехников",
		GENITIVE = "шкафчика для формы робототехников",
		DATIVE = "шкафчику для формы робототехников",
		ACCUSATIVE = "шкафчик для формы робототехников",
		INSTRUMENTAL = "шкафчиком для формы робототехников",
		PREPOSITIONAL = "шкафчике для формы робототехников",
	)

/obj/structure/closet/wardrobe/robotics_black/populate_contents()
	new /obj/item/clothing/under/rank/roboticist(src)
	new /obj/item/clothing/under/rank/roboticist(src)
	new /obj/item/clothing/under/rank/roboticist/skirt(src)
	new /obj/item/clothing/under/rank/roboticist/skirt(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/gloves/fingerless(src)
	new /obj/item/clothing/gloves/fingerless(src)
	new /obj/item/clothing/head/soft/black(src)
	new /obj/item/clothing/head/soft/black(src)

/obj/structure/closet/wardrobe/chemistry_white
	name = "chemistry wardrobe"
	icon_state = "chem"

/obj/structure/closet/wardrobe/chemistry_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы химиков",
		GENITIVE = "шкафчика для формы химиков",
		DATIVE = "шкафчику для формы химиков",
		ACCUSATIVE = "шкафчик для формы химиков",
		INSTRUMENTAL = "шкафчиком для формы химиков",
		PREPOSITIONAL = "шкафчике для формы химиков",
	)

/obj/structure/closet/wardrobe/chemistry_white/populate_contents()
	new /obj/item/clothing/under/rank/chemist(src)
	new /obj/item/clothing/under/rank/chemist(src)
	new /obj/item/clothing/under/rank/chemist/skirt(src)
	new /obj/item/clothing/under/rank/chemist/skirt(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/suit/storage/labcoat/chemist(src)
	new /obj/item/clothing/suit/storage/labcoat/chemist(src)
	new /obj/item/storage/backpack/chemistry(src)
	new /obj/item/storage/backpack/chemistry(src)
	new /obj/item/storage/backpack/satchel_chem(src)
	new /obj/item/storage/backpack/satchel_chem(src)
	new /obj/item/storage/bag/chemistry(src)
	new /obj/item/storage/bag/chemistry(src)
	new /obj/item/clothing/mask/gas(src)
	new /obj/item/clothing/mask/gas(src)

/obj/structure/closet/wardrobe/genetics_white
	name = "genetics wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/genetics_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы генетиков",
		GENITIVE = "шкафчика для формы генетиков",
		DATIVE = "шкафчику для формы генетиков",
		ACCUSATIVE = "шкафчик для формы генетиков",
		INSTRUMENTAL = "шкафчиком для формы генетиков",
		PREPOSITIONAL = "шкафчике для формы генетиков",
	)

/obj/structure/closet/wardrobe/genetics_white/populate_contents()
	new /obj/item/clothing/under/rank/geneticist(src)
	new /obj/item/clothing/under/rank/geneticist(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/suit/storage/labcoat/genetics(src)
	new /obj/item/clothing/suit/storage/labcoat/genetics(src)
	new /obj/item/storage/backpack/genetics(src)
	new /obj/item/storage/backpack/genetics(src)
	new /obj/item/storage/backpack/satchel_gen(src)
	new /obj/item/storage/backpack/satchel_gen(src)

/obj/structure/closet/wardrobe/virology_white
	name = "virology wardrobe"
	icon_state = "vir"

/obj/structure/closet/wardrobe/virology_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы вирусологов",
		GENITIVE = "шкафчика для формы вирусологов",
		DATIVE = "шкафчику для формы вирусологов",
		ACCUSATIVE = "шкафчик для формы вирусологов",
		INSTRUMENTAL = "шкафчиком для формы вирусологов",
		PREPOSITIONAL = "шкафчике для формы вирусологов",
	)

/obj/structure/closet/wardrobe/virology_white/populate_contents()
	new /obj/item/clothing/under/rank/virologist(src)
	new /obj/item/clothing/under/rank/virologist(src)
	new /obj/item/clothing/under/rank/virologist/skirt(src)
	new /obj/item/clothing/under/rank/virologist/skirt(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/suit/storage/labcoat/virologist(src)
	new /obj/item/clothing/suit/storage/labcoat/virologist(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/storage/backpack/virology(src)
	new /obj/item/storage/backpack/virology(src)
	new /obj/item/storage/backpack/satchel_vir(src)
	new /obj/item/storage/backpack/satchel_vir(src)

/obj/structure/closet/wardrobe/medic_white
	name = "medical wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/medic_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для медицинской формы",
		GENITIVE = "шкафчика для медицинской формы",
		DATIVE = "шкафчику для медицинской формы",
		ACCUSATIVE = "шкафчик для медицинской формы",
		INSTRUMENTAL = "шкафчиком для медицинской формы",
		PREPOSITIONAL = "шкафчике для медицинской формы",
	)

/obj/structure/closet/wardrobe/medic_white/populate_contents()
	new /obj/item/clothing/under/rank/medical(src)
	new /obj/item/clothing/under/rank/medical(src)
	new /obj/item/clothing/under/rank/medical/skirt(src)
	new /obj/item/clothing/under/rank/medical/skirt(src)
	new /obj/item/clothing/under/rank/medical/blue(src)
	new /obj/item/clothing/under/rank/medical/green(src)
	new /obj/item/clothing/under/rank/medical/purple(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/under/medigown(src)
	new /obj/item/clothing/head/headmirror(src)
	new /obj/item/clothing/head/headmirror(src)

/obj/structure/closet/wardrobe/intern_white
	name = "intern wardrobe"
	custom_door_overlay = "white"

/obj/structure/closet/wardrobe/intern_white/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы интернов",
		GENITIVE = "шкафчика для формы интернов",
		DATIVE = "шкафчику для формы интернов",
		ACCUSATIVE = "шкафчик для формы интернов",
		INSTRUMENTAL = "шкафчиком для формы интернов",
		PREPOSITIONAL = "шкафчике для формы интернов",
	)

/obj/structure/closet/wardrobe/intern_white/populate_contents()
	new /obj/item/clothing/under/rank/medical/intern(src)
	new /obj/item/clothing/under/rank/medical/intern(src)
	new /obj/item/clothing/under/rank/medical/intern/skirt(src)
	new /obj/item/clothing/under/rank/medical/intern/skirt(src)
	new /obj/item/clothing/under/rank/medical/intern/assistant(src)
	new /obj/item/clothing/under/rank/medical/intern/assistant(src)
	new /obj/item/clothing/under/rank/medical/intern/assistant/skirt(src)
	new /obj/item/clothing/under/rank/medical/intern/assistant/skirt(src)
	new /obj/item/clothing/under/rank/medical/lightgreen
	new /obj/item/clothing/under/rank/medical/lightgreen
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/suit/storage/labcoat(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/storage/backpack/satchel_med(src)
	new /obj/item/storage/backpack/satchel_med(src)
	new /obj/item/storage/backpack/satchel_med(src)
	new /obj/item/storage/backpack/satchel_med(src)

/obj/structure/closet/wardrobe/grey
	name = "grey wardrobe"
	custom_door_overlay = "grey"

/obj/structure/closet/wardrobe/grey/get_ru_names()
	return alist(
		NOMINATIVE = "серый шкафчик для одежды",
		GENITIVE = "серого шкафчика для одежды",
		DATIVE = "серому шкафчику для одежды",
		ACCUSATIVE = "серый шкафчик для одежды",
		INSTRUMENTAL = "серым шкафчиком для одежды",
		PREPOSITIONAL = "сером шкафчике для одежды",
	)

/obj/structure/closet/wardrobe/grey/populate_contents()
	new /obj/item/clothing/under/color/grey(src)
	new /obj/item/clothing/under/color/grey(src)
	new /obj/item/clothing/under/color/grey(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/shoes/color/black(src)
	new /obj/item/clothing/head/soft/grey(src)
	new /obj/item/clothing/head/soft/grey(src)
	new /obj/item/clothing/head/soft/grey(src)
	if(prob(50))
		new /obj/item/storage/backpack/duffel(src)
	if(prob(40))
		new /obj/item/clothing/under/assistantformal(src)
	if(prob(40))
		new /obj/item/clothing/under/assistantformal(src)

/obj/structure/closet/wardrobe/mixed
	name = "mixed wardrobe"
	custom_door_overlay = "mixed"

/obj/structure/closet/wardrobe/mixed/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик с разной одеждой",
		GENITIVE = "шкафчика с разной одеждой",
		DATIVE = "шкафчику с разной одеждой",
		ACCUSATIVE = "шкафчик с разной одеждой",
		INSTRUMENTAL = "шкафчиком с разной одеждой",
		PREPOSITIONAL = "шкафчике с разной одеждой",
	)

/obj/structure/closet/wardrobe/mixed/populate_contents()
	new /obj/item/clothing/under/color/blue(src)
	new /obj/item/clothing/under/color/yellow(src)
	new /obj/item/clothing/under/color/green(src)
	new /obj/item/clothing/under/color/orange(src)
	new /obj/item/clothing/under/color/pink(src)
	new /obj/item/clothing/under/dress/plaid_blue(src)
	new /obj/item/clothing/under/dress/plaid_red(src)
	new /obj/item/clothing/under/dress/plaid_purple(src)
	new /obj/item/clothing/shoes/color/blue(src)
	new /obj/item/clothing/shoes/color/yellow(src)
	new /obj/item/clothing/shoes/color/green(src)
	new /obj/item/clothing/shoes/color/orange(src)
	new /obj/item/clothing/shoes/color/purple(src)
	new /obj/item/clothing/shoes/leather(src)

/obj/structure/closet/wardrobe/coroner
	name = "coroner wardrobe"
	icon_state = "coroner"

/obj/structure/closet/wardrobe/coroner/get_ru_names()
	return alist(
		NOMINATIVE = "шкафчик для формы патологоанатома",
		GENITIVE = "шкафчика для формы патологоанатома",
		DATIVE = "шкафчику для формы патологоанатома",
		ACCUSATIVE = "шкафчик для формы патологоанатома",
		INSTRUMENTAL = "шкафчиком для формы патологоанатома",
		PREPOSITIONAL = "шкафчике для формы патологоанатома",
	)

/obj/structure/closet/wardrobe/coroner/populate_contents()
	if(prob(50))
		new /obj/item/storage/backpack/medic(src)
	else
		new /obj/item/storage/backpack/satchel_med(src)
	new /obj/item/storage/backpack/duffel/medical(src)
	new /obj/item/clothing/suit/storage/labcoat/mortician(src)
	new /obj/item/clothing/shoes/color/white(src)
	new /obj/item/clothing/under/rank/medical/mortician(src)
	new /obj/item/clothing/head/surgery/black(src)
