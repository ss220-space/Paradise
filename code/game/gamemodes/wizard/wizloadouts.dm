//Contains wizard loadouts and associated unique spells

//Standard loadouts, which are meant to be suggestions for beginners. Should always be worth exactly 10 spell points, and only contain standard wizard spells/items.
/datum/spellbook_entry/loadout/mutant
	name = "Атакующий уклон: мутант"
	feedback_name = "Offense Focus : Mutant"
	desc = "Набор заклинаний, построенный вокруг \"Мутации\" как основного источника урона: она даёт защиту от оглушения, лазерное зрение и сильные удары. <br> \
		\"Эфирный прыжок\" и \"Прыжок\" обеспечивают побег и мобильность, а \"Магические снаряды\" и \"Дезинтегрирование\" вместе подходят для опасных или ключевых целей. <br> \
		Поскольку в наборе нет ни лечения, ни воскрешения, лечебные предметы стоит искать на станции, а также стараться не получить урон вовсе. <br><br> \
		</i>Даёт \"Мутацию\", \"Эфирный прыжок\", \"Прыжок\", \"Магические снаряды\" и \"Дезинтегрирование\".<i>"
	spells_path = list(
		/datum/action/cooldown/spell/mutate,
		/datum/action/cooldown/spell/jaunt/ethereal_jaunt,
		/datum/action/cooldown/spell/teleport/radius_turf/blink,
		/datum/action/cooldown/spell/aoe/magic_missile,
		/datum/action/cooldown/spell/touch/disintegrate,
	)

/datum/spellbook_entry/loadout/lich
	name = "Защитный уклон: лич"
	feedback_name = "Defense Focus : Lich"
	desc = "Этот набор использует заклинание \"Связь души\", чтобы обезопасить вашу жизнь в качестве лича и позволить применять более опасные атакующие заклинания. <br> \
		\"Эфирный прыжок\" обеспечивает побег, \"Огненный шар\" и \"Форма прута\" — ваши атакующие заклинания, а \"Отключение технологий\" и \"Великий силовой барьер\" дают возможность отключать снаряжение СБ или преграждать им путь. <br> \
		После использования \"Связи души\" позаботьтесь о том, чтобы спрятать предмет, выбранный вашим филактерием: вы не сможете воскреснуть, если он уничтожен или находится слишком далеко от вашего тела! <br><br> \
		</i>Даёт \"Связь души\", \"Эфирный прыжок\", \"Огненный шар\", \"Форму прута\", \"Отключение технологий\" и \"Великий силовой барьер\".<i>"
	spells_path = list(
		/datum/action/cooldown/spell/lichdom,
		/datum/action/cooldown/spell/jaunt/ethereal_jaunt,
		/datum/action/cooldown/spell/pointed/projectile/fireball,
		/datum/action/cooldown/spell/rod_form,
		/datum/action/cooldown/spell/emplosion/disable_tech,
		/datum/action/cooldown/spell/forcewall/greater,
	)
	is_ragin_restricted = TRUE

/datum/spellbook_entry/loadout/wands
	name = "Вспомогательный уклон: жезлы"
	feedback_name = "Utility Focus : Wands"
	desc = "Этот набор содержит пояс с жезлами: атакующими, защитными и вспомогательными. У жезлов ограниченное число зарядов, но их можно частично восполнить входящим в набор заклинанием \"Заряд\". <br> \
		\"Эфирный прыжок\" и \"Прыжок\" обеспечивают побег и мобильность, а \"Дезинтегрирование\" и \"Отталкивание\" позволяют уничтожать или отбрасывать любого, кто подберётся слишком близко. <br> \
		Не позволяйте экипажу станции завладеть вашими жезлами: даже в их руках они смертельно опасны. Помните, что жезл воскрешения можно применить на себе для полного исцеления! <br><br> \
		</i>Даёт пояс с жезлами, \"Заряд\", \"Эфирный прыжок\", \"Прыжок\", \"Отталкивание\" и \"Дезинтегрирование\".<i>"
	items_path = list(/obj/item/storage/belt/wands/full)
	spells_path = list(
		/datum/action/cooldown/spell/charge,
		/datum/action/cooldown/spell/jaunt/ethereal_jaunt,
		/datum/action/cooldown/spell/teleport/radius_turf/blink,
		/datum/action/cooldown/spell/aoe/repulse,
		/datum/action/cooldown/spell/touch/disintegrate,
	)

//Unique loadouts, which are more gimmicky. Should contain some unique spell or item that separates it from just buying standard wiz spells, and be balanced around a 10 spell point cost.
/datum/spellbook_entry/loadout/mimewiz
	name = "Силенцио"
	feedback_name = "Silencio"
	desc = "...<br><br> \
		</i>Даёт руководства \"Пальцы-пистолеты\" и \"Великая Невидимая стена\", одеяние мима, трость и клейкую ленту, \"Эфирный прыжок\", \"Прыжок\", \"Телепортацию\", \"Мимическое недомогание\", \"Стук\" и \"Остановку времени\".<i>"
	items_path = list(
		/obj/item/spellbook/oneuse/mime/fingergun,
		/obj/item/spellbook/oneuse/mime/greaterwall,
		/obj/item/clothing/suit/wizrobe/mime,
		/obj/item/clothing/head/wizard/mime,
		/obj/item/clothing/mask/gas/mime/wizard,
		/obj/item/clothing/shoes/sandal/marisa,
		/obj/item/cane,
		/obj/item/stack/tape_roll,
	)
	spells_path = list(
		/datum/action/cooldown/spell/jaunt/ethereal_jaunt,
		/datum/action/cooldown/spell/teleport/radius_turf/blink,
		/datum/action/cooldown/spell/teleport/area_teleport/wizard,
		/datum/action/cooldown/spell/touch/mime_malaise,
		/datum/action/cooldown/spell/aoe/knock,
		/datum/action/cooldown/spell/conjure/timestop,
		/datum/action/cooldown/spell/mime,
	)
	category = SPELLBOOK_CATEGORY_UNIQUE
	destroy_spellbook = TRUE

/datum/spellbook_entry/loadout/mimewiz/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	if(user.mind)
		ADD_TRAIT(user.mind, TRAIT_MIMING, UNIQUE_TRAIT_SOURCE(user.mind))
	..()

/datum/spellbook_entry/loadout/gunreaper
	name = "Жнец с револьвером"
	feedback_name = "Gunslinging Reaper"
	desc = "Клонированные снова и снова, души на этой станции жаждут заслуженного покоя.<br> \
		Отправьте их в загробную жизнь — по одному нажатию курка за раз. <br> \
		Вам, вероятно, придётся искать на станции дополнительные патроны или оружие. <br><br>\
		</i>Даёт револьвер .357, 4 ускорителя заряжания с патронами, \"Эфирный прыжок\", \"Прыжок\", \"Мгновенные призывы\", \"Без одежды\" и \"Связь души\", а также уникальный костюм.<i>"
	items_path = list(
		/obj/item/gun/projectile/revolver,
		/obj/item/ammo_box/speedloader/a357,
		/obj/item/ammo_box/speedloader/a357,
		/obj/item/ammo_box/speedloader/a357,
		/obj/item/ammo_box/speedloader/a357,
		/obj/item/clothing/under/syndicate,
	)
	spells_path = list(
		/datum/action/cooldown/spell/jaunt/ethereal_jaunt,
		/datum/action/cooldown/spell/teleport/radius_turf/blink,
		/datum/action/cooldown/spell/summon_item,
		/datum/action/cooldown/spell/no_clothes,
		/datum/action/cooldown/spell/lichdom/gunslinger,
	)
	category = SPELLBOOK_CATEGORY_UNIQUE
	destroy_spellbook = TRUE
	is_ragin_restricted = TRUE

/datum/action/cooldown/spell/lichdom/gunslinger/equip_lich(mob/living/carbon/human/user)
	user.equip_to_slot_or_del(new /obj/item/clothing/suit/storage/det_suit(user), ITEM_SLOT_CLOTH_OUTER)
	user.equip_to_slot_or_del(new /obj/item/clothing/shoes/combat(user), ITEM_SLOT_FEET)
	user.equip_to_slot_or_del(new /obj/item/clothing/gloves/combat(user), ITEM_SLOT_GLOVES)
	user.equip_to_slot_or_del(new /obj/item/clothing/under/syndicate(user), ITEM_SLOT_CLOTH_INNER)
