///////// MARK 1: ENTRY //////////

// MARK: BLOCK 1.1: SPELLBOOK BASE & PROCS

/datum/spellbook_entry
	var/name = "Название"
	var/is_ragin_restricted = FALSE // FALSE if this is buyable on ragin mages, TRUE if it's not.
	var/desc = ""
	var/category = SPELLBOOK_CATEGORY_OFFENSIVE
	var/cost = 2
	var/refundable = TRUE
	var/spell_type = /datum/action/cooldown/spell
	var/datum/action/cooldown/spell/spell = null //Since spellbooks can be used by only one person anyway we can track the actual spell
	/// English name used for blackbox statistics when `name` is localized.
	var/feedback_name = null
	var/buy_word = "Выучить"
	var/limit //used to prevent a spellbook_entry from being bought more than X times with one wizard spellbook

/datum/spellbook_entry/proc/CanBuy(mob/living/carbon/human/user, obj/item/spellbook/book) // Specific circumstances
	if(book.uses < cost || limit == 0)
		return FALSE
	return TRUE

/datum/spellbook_entry/proc/Buy(mob/living/carbon/human/user, obj/item/spellbook/book) //return TRUE on success
	if(!spell)
		spell = new spell_type()

	return LearnSpell(user, book, spell)

/datum/spellbook_entry/proc/LearnSpell(mob/living/carbon/human/user, obj/item/spellbook/book, datum/action/cooldown/spell/newspell)
	for(var/datum/action/cooldown/spell/aspell in user.mind.spell_list)
		if(initial(newspell.name) == initial(aspell.name)) // Not using directly in case it was learned from one spellbook then upgraded in another
			if(aspell.spell_level >= aspell.spell_max_level)
				to_chat(user, span_warning("Это заклинание уже нельзя улучшить."))
				return FALSE
			else
				aspell.level_spell()
				if(aspell.spell_level >= aspell.spell_max_level)
					to_chat(user, span_notice("Это заклинание уже нельзя усилить."))
				return TRUE
	//No same spell found - just learn it
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, feedback_name || newspell.english_name || name)
	user.mind.AddSpell(newspell)
	to_chat(user, span_notice("Вы изучили \"[newspell.name]\"."))
	return TRUE

/datum/spellbook_entry/proc/CanRefund(mob/living/carbon/human/user, obj/item/spellbook/book)
	if(!refundable)
		return FALSE
	if(!spell)
		spell = new spell_type()
	for(var/datum/action/cooldown/spell/aspell in user.mind.spell_list)
		if(initial(spell.name) == initial(aspell.name))
			return TRUE
	return FALSE

/datum/spellbook_entry/proc/Refund(mob/living/carbon/human/user, obj/item/spellbook/book)//return point value or -1 for failure
	var/area/centcom/wizard_station/A = locate()
	if(!(user in A.contents))
		to_chat(user, span_warning("Вернуть заклинания можно только в логове мага."))
		return -1
	if(!spell) //This happens when the spell's source is from another spellbook, from loadouts, or adminery, this create a new template temporary spell
		spell = new spell_type()
	var/spell_levels = 0
	for(var/datum/action/cooldown/spell/aspell in user.mind.spell_list)
		if(initial(spell.name) == initial(aspell.name))
			spell_levels = aspell.spell_level
			user.mind.RemoveSpell(aspell)
			if(spell) //If we created a temporary spell above, delete it now.
				QDEL_NULL(spell)
			return cost * (spell_levels)
	return -1

/datum/spellbook_entry/proc/GetInfo()
	if(!spell)
		spell = new spell_type()
	var/dat =""
	dat += "<b>[name]</b>"
	dat += " Перезарядка:[spell.cooldown_time/10] секунд[DECL_U_Y_0(spell.cooldown_time/10)]"
	dat += " Стоимость:[cost] очк[DECL_O_A_OV(cost)]<br>"
	dat += "<i>[spell.desc][desc]</i><br>"
	dat += "[(spell.spell_requirements & SPELL_REQUIRES_WIZARD_GARB)?"Нужна мантия мага":"Можно колдовать без мантии"]<br>"
	return dat


// MARK: BLOCK 1.2: SPELLS

// --- Offensive ---
/datum/spellbook_entry/blind
	name = "Слепота"
	spell_type = /datum/action/cooldown/spell/aoe/blind
	cost = 1

/datum/spellbook_entry/lightningbolt
	name = "Удар молнии"
	spell_type = /datum/action/cooldown/spell/charged/beam/tesla
	cost = 1

/datum/spellbook_entry/cluwne
	name = "Проклятие клувни"
	spell_type = /datum/action/cooldown/spell/touch/cluwne

/datum/spellbook_entry/banana_touch
	name = "Банановое касание"
	spell_type = /datum/action/cooldown/spell/touch/banana_touch
	cost = 1

/datum/spellbook_entry/mime_malaise
	name = "Мимическое недомогание"
	spell_type = /datum/action/cooldown/spell/touch/mime_malaise
	cost = 1

/datum/spellbook_entry/horseman
	name = "Проклятие лошадиноголового"
	spell_type = /datum/action/cooldown/spell/pointed/horsemask

/datum/spellbook_entry/disintegrate
	name = "Дезинтегрирование"
	spell_type = /datum/action/cooldown/spell/touch/disintegrate

/datum/spellbook_entry/fireball
	name = "Огненный шар"
	spell_type = /datum/action/cooldown/spell/pointed/projectile/fireball

/datum/spellbook_entry/fleshtostone
	name = "Плоть в камень"
	spell_type = /datum/action/cooldown/spell/touch/flesh_to_stone

/datum/spellbook_entry/mutate
	name = "Мутация"
	spell_type = /datum/action/cooldown/spell/mutate

/datum/spellbook_entry/rod_form
	name = "Форма прута"
	spell_type = /datum/action/cooldown/spell/rod_form

/datum/spellbook_entry/infinite_guns
	name = "Слабый призыв оружия"
	spell_type = /datum/action/cooldown/spell/conjure_item/infinity_guns

/datum/spellbook_entry/goliath_tentacles
	name = "Призыв щупалец"
	spell_type = /datum/action/cooldown/spell/pointed/goliath_tentacles
	cost = 1

/datum/spellbook_entry/legion_skulls
	name = "Призыв черепов"
	spell_type = /datum/action/cooldown/spell/conjure/legion_skulls
	cost = 1

/datum/spellbook_entry/goliath_dash
	name = "Рывок голиафа"
	spell_type = /datum/action/cooldown/spell/pointed/goliath_dash
	cost = 1

/datum/spellbook_entry/watchers_look
	name = "Взгляд наблюдателя"
	spell_type = /datum/action/cooldown/spell/pointed/projectile/watchers_look
	cost = 1

// --- Defensive ---
/datum/spellbook_entry/disabletech
	name = "Отключение технологий"
	spell_type = /datum/action/cooldown/spell/emplosion/disable_tech
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	cost = 1

/datum/spellbook_entry/forcewall
	name = "Силовой барьер"
	spell_type = /datum/action/cooldown/spell/forcewall
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	cost = 1

/datum/spellbook_entry/greaterforcewall
	name = "Великий силовой барьер"
	spell_type = /datum/action/cooldown/spell/forcewall/greater
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	cost = 1

/datum/spellbook_entry/rathens
	name = "Секрет Ратена"
	spell_type = /datum/action/cooldown/spell/aoe/rathens_secret
	category = SPELLBOOK_CATEGORY_DEFENSIVE

/datum/spellbook_entry/repulse
	name = "Отталкивание"
	spell_type = /datum/action/cooldown/spell/aoe/repulse
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	cost = 1

/datum/spellbook_entry/smoke
	name = "Дым"
	spell_type = /datum/action/cooldown/spell/smoke
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	cost = 1

/datum/spellbook_entry/lichdom
	name = "Связь души"
	spell_type = /datum/action/cooldown/spell/lichdom
	category = SPELLBOOK_CATEGORY_DEFENSIVE
	is_ragin_restricted = TRUE

/datum/spellbook_entry/magicm
	name = "Магические снаряды"
	spell_type = /datum/action/cooldown/spell/aoe/magic_missile
	category = SPELLBOOK_CATEGORY_DEFENSIVE

/datum/spellbook_entry/timestop
	name = "Остановка времени"
	feedback_name = "Time Stop"
	spell_type = /datum/action/cooldown/spell/conjure/timestop
	category = SPELLBOOK_CATEGORY_DEFENSIVE

/datum/spellbook_entry/sacred_flame
	name = "Священное пламя и иммунитет к огню"
	feedback_name = "Sacred Flame and Fire Immunity"
	spell_type = /datum/action/cooldown/spell/aoe/sacred_flame
	cost = 1
	category = SPELLBOOK_CATEGORY_DEFENSIVE

/datum/spellbook_entry/sacred_flame/LearnSpell(mob/living/carbon/human/user, obj/item/spellbook/book, datum/action/cooldown/spell/newspell)
	to_chat(user, span_notice("Вы чувствуете себя огнеупорн[GEND_YM_OI_YM_YMI(user)]."))
	ADD_TRAIT(user, TRAIT_RESIST_HEAT, MAGIC_TRAIT)
	return ..()

/datum/spellbook_entry/sacred_flame/Refund(mob/living/carbon/human/user, obj/item/spellbook/book)
	to_chat(user, span_warning("Вы больше не чувствуете себя огнеупорн[GEND_YM_OI_YM_YMI(user)]."))
	REMOVE_TRAIT(user, TRAIT_RESIST_HEAT, MAGIC_TRAIT)
	return ..()

// --- Mobility ---
/datum/spellbook_entry/knock
	name = "Стук"
	spell_type = /datum/action/cooldown/spell/aoe/knock
	category = SPELLBOOK_CATEGORY_MOBILITY
	cost = 1

/datum/spellbook_entry/greaterknock
	name = "Великий стук"
	spell_type = /datum/action/cooldown/spell/greater_knock
	category = SPELLBOOK_CATEGORY_MOBILITY
	refundable = 0 //global effect on cast

/datum/spellbook_entry/blink
	name = "Прыжок"
	spell_type = /datum/action/cooldown/spell/teleport/radius_turf/blink
	category = SPELLBOOK_CATEGORY_MOBILITY

/datum/spellbook_entry/jaunt
	name = "Эфирный прыжок"
	spell_type = /datum/action/cooldown/spell/jaunt/ethereal_jaunt
	category = SPELLBOOK_CATEGORY_MOBILITY

/datum/spellbook_entry/spacetime_dist
	name = "Искажение пространства-времени"
	spell_type = /datum/action/cooldown/spell/aoe/spacetime_dist
	cost = 1 //Better defence than greater forcewall (maybe) but good luck hitting anyone, so 1 point.
	category = SPELLBOOK_CATEGORY_MOBILITY

/datum/spellbook_entry/mindswap
	name = "Подмена сознания"
	feedback_name = "Mindswap"
	spell_type = /datum/action/cooldown/spell/pointed/mindswap
	category = SPELLBOOK_CATEGORY_MOBILITY

/datum/spellbook_entry/teleport
	name = "Телепортация"
	spell_type = /datum/action/cooldown/spell/teleport/area_teleport/wizard
	category = SPELLBOOK_CATEGORY_MOBILITY

/datum/spellbook_entry/nullspace_box
	name = "Призыв блюспейс коробки"
	spell_type = /datum/action/cooldown/spell/nullbox
	cost = 1
	category = SPELLBOOK_CATEGORY_MOBILITY

// --- Assistance ---
/datum/spellbook_entry/shapeshift
	name = "Изменение формы"
	spell_type = /datum/action/cooldown/spell/shapeshift/animal_form
	category = SPELLBOOK_CATEGORY_ASSISTANCE

/datum/spellbook_entry/charge
	name = "Заряд"
	spell_type = /datum/action/cooldown/spell/charge
	category = SPELLBOOK_CATEGORY_ASSISTANCE
	cost = 1

/datum/spellbook_entry/summonitem
	name = "Мгновенные призывы"
	feedback_name = "Summon Item"
	spell_type = /datum/action/cooldown/spell/summon_item
	category = SPELLBOOK_CATEGORY_ASSISTANCE
	cost = 1

/datum/spellbook_entry/noclothes
	name = "Без одежды"
	feedback_name = "Remove Clothes Requirement"
	spell_type = /datum/action/cooldown/spell/no_clothes
	category = SPELLBOOK_CATEGORY_ASSISTANCE

/datum/spellbook_entry/healtouch
	name = "Целебное касание"
	spell_type = /datum/action/cooldown/spell/touch/healtouch
	category = SPELLBOOK_CATEGORY_ASSISTANCE
	cost = 1


// MARK: BLOCK 1.3: RITUALS & EVENTS

/datum/spellbook_entry/summon
	name = "Призыв"
	category = SPELLBOOK_CATEGORY_RITUALS
	refundable = FALSE
	buy_word = "Прочесть"
	var/active = FALSE

/datum/spellbook_entry/summon/CanBuy(mob/living/carbon/human/user, obj/item/spellbook/book)
	return ..() && !active

/datum/spellbook_entry/summon/GetInfo()
	var/dat =""
	dat += "<b>[name]</b>"
	if(cost>0)
		dat += " Стоимость:[cost] очк[DECL_O_A_OV(cost)]<br>"
	else
		dat += " Бесплатно<br>"
	dat += "<i>[desc]</i><br>"
	if(active)
		dat += "<b>Уже произнесено!</b><br>"
	return dat

/datum/spellbook_entry/summon/ghosts
	name = "Призыв призраков"
	feedback_name = "Summon Ghosts"
	desc = "Напугайте экипаж, заставив их увидеть мёртвых. Учтите: призраки капризны и порой злопамятны, а некоторые используют свои крайне скромные способности, чтобы досадить вам."
	cost = 0
	is_ragin_restricted = TRUE

/datum/spellbook_entry/summon/ghosts/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	new /datum/event/wizard/ghost()
	active = TRUE
	to_chat(user, span_notice("Вы призвали призраков!"))
	playsound(get_turf(user), 'sound/effects/ghost2.ogg', 50, TRUE)
	return TRUE

/datum/spellbook_entry/summon/guns
	name = "Призыв оружия"
	feedback_name = "Summon Guns"
	desc = "Ничего не может пойти не так, если вооружить экипаж безумцев, только и ждущих повода убить вас. Велика вероятность, что они сначала перестреляют друг друга."
	is_ragin_restricted = TRUE

/datum/spellbook_entry/summon/guns/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, feedback_name || name)
	rightandwrong(SUMMON_GUNS, user, 10)
	active = TRUE
	playsound(get_turf(user), 'sound/magic/castsummon.ogg', 50, TRUE)
	to_chat(user, span_notice("Вы призвали оружие!"))
	return TRUE

/datum/spellbook_entry/summon/magic
	name = "Призыв заклинаний"
	feedback_name = "Summon Magic"
	desc = "Поделитесь чудесами магии с экипажем и одновременно покажите, почему им нельзя её доверять."
	is_ragin_restricted = TRUE

/datum/spellbook_entry/summon/magic/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, feedback_name || name)
	rightandwrong(SUMMON_MAGIC, user, 10)
	active = TRUE
	playsound(get_turf(user), 'sound/magic/castsummon.ogg', 50, TRUE)
	to_chat(user, span_notice("Вы призвали магию!"))
	return TRUE


// MARK: BLOCK 1.4: MAGICAL ITEMS

/datum/spellbook_entry/item
	name = "Купить предмет"
	refundable = 0
	buy_word = "Призвать"
	var/spawn_on_floor = FALSE
	var/item_path = null

/datum/spellbook_entry/item/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	var/obj/item/purchased_item
	if(spawn_on_floor == FALSE)
		purchased_item = new item_path()
		user.put_in_hands(purchased_item)
	else
		purchased_item = new item_path(user.loc)
	purchased_item.AddElement(/datum/element/antagonist_critical_item, "Wizard")
	if(user.mind)
		set_antagonist_critical_item_owner(purchased_item, user.mind)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, feedback_name || name)
	return TRUE

/datum/spellbook_entry/item/GetInfo()
	var/dat =""
	dat += "<b>[name]</b>"
	dat += " Стоимость:[cost] очк[DECL_O_A_OV(cost)]<br>"
	dat += "<i>[desc]</i><br>"
	return dat

// --- Artefacts ---
/datum/spellbook_entry/item/necrostone
	name = "Некромантический камень"
	feedback_name = "A Necromantic Stone"
	desc = "Некромантический камень способен воскресить трёх мёртвых как скелетов-прислужников, которыми вы сможете командовать."
	item_path = /obj/item/necromantic_stone
	category = SPELLBOOK_CATEGORY_ARTEFACTS

/datum/spellbook_entry/item/scryingorb
	name = "Всевидящая сфера"
	feedback_name = "Scrying Orb"
	desc = "Раскалённая сфера потрескивающей энергии. Если использовать её, вы сможете становиться призраком — это позволит вам без труда шпионить за станцией. Кроме того, покупка сферы навсегда даёт вам рентгеновское зрение."
	item_path = /obj/item/scrying
	category = SPELLBOOK_CATEGORY_ARTEFACTS

/datum/spellbook_entry/item/scryingorb/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	if(..())
		if(!HAS_TRAIT_FROM(user, TRAIT_XRAY, MAGIC_TRAIT))
			ADD_TRAIT(user, TRAIT_XRAY_VISION, MAGIC_TRAIT)
			ADD_TRAIT(user, TRAIT_NIGHT_VISION, MAGIC_TRAIT)
			user.update_sight()
			to_chat(user, span_notice("Стены внезапно исчезают."))
	return TRUE

/datum/spellbook_entry/item/soulstones
	name = "Шесть осколков камня души и заклинание \"Создатель\""
	feedback_name = "Six Soul Stone Shards and the spell Artificer"
	desc = "Осколки камня души — древние инструменты, способные захватывать и использовать души мёртвых и умирающих. Заклинание \"Создатель\" позволяет создавать тайные машины, которыми управляют пойманные души."
	item_path = /obj/item/storage/belt/soulstone/full
	category = SPELLBOOK_CATEGORY_ARTEFACTS

/datum/spellbook_entry/item/soulstones/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	. = ..()
	if(.)
		user.mind.AddSpell(new /datum/action/cooldown/spell/conjure/construct)
	return .

/datum/spellbook_entry/item/wands
	name = "Набор жезлов"
	feedback_name = "Wand Assortment"
	desc = "Коллекция жезлов на все случаи жизни. Жезлы не перезаряжаются, поэтому расходуйте их расчётливо. Поставляется в удобном поясе."
	item_path = /obj/item/storage/belt/wands/full
	category = SPELLBOOK_CATEGORY_ARTEFACTS

// --- Spell books ---
/datum/spellbook_entry/item/kit_spell_book
	name = "Набор случайных книг заклинаний"
	feedback_name = "Kit random spell book"
	desc = "Набор случайных книг заклинаний! Даёт четыре книги сразу по цене четырёх книг? Или дороже!"
	item_path = /obj/item/storage/box/wizard/kit_spell_book
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 4

/datum/spellbook_entry/item/fireball_spell_book
	name = "Книга заклинаний \"Огненный шар\""
	feedback_name = "Fireball spell book"
	desc = "Обучает заклинанию \"Огненный шар\"."
	item_path = /obj/item/spellbook/oneuse/fireball
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS

/datum/spellbook_entry/item/smoke_spell_book
	name = "Книга заклинаний \"Дым\""
	feedback_name = "Smoke spell book"
	desc = "Обучает заклинанию \"Дым\"."
	item_path = /obj/item/spellbook/oneuse/smoke
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/blind_spell_book
	name = "Книга заклинаний \"Слепота\""
	feedback_name = "Blind spell book"
	desc = "Обучает заклинанию \"Слепота\"."
	item_path = /obj/item/spellbook/oneuse/blind
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/mindswap_spell_book
	name = "Книга заклинаний \"Подмена сознания\""
	feedback_name = "Mindswap spell book"
	desc = "Обучает заклинанию \"Подмена сознания\"."
	item_path = /obj/item/spellbook/oneuse/mindswap
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS

/datum/spellbook_entry/item/forcewall_spell_book
	name = "Книга заклинаний \"Силовой барьер\""
	feedback_name = "Forcewall spell book"
	desc = "Обучает заклинанию \"Силовой барьер\"."
	item_path = /obj/item/spellbook/oneuse/forcewall
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/knock_spell_book
	name = "Книга заклинаний \"Стук\""
	feedback_name = "Knock spell book"
	desc = "Обучает заклинанию \"Стук\"."
	item_path = /obj/item/spellbook/oneuse/knock
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/horsemask_spell_book
	name = "Книга заклинаний \"Проклятие лошадиноголового\""
	feedback_name = "Horsemask spell book"
	desc = "Обучает заклинанию \"Проклятие лошадиноголового\"."
	item_path = /obj/item/spellbook/oneuse/horsemask
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS

/datum/spellbook_entry/item/charge_spell_book
	name = "Книга заклинаний \"Заряд\""
	feedback_name = "Charge spell book"
	desc = "Обучает заклинанию \"Заряд\"."
	item_path = /obj/item/spellbook/oneuse/charge
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/summonitem_spell_book
	name = "Книга заклинаний \"Мгновенные призывы\""
	feedback_name = "Summon item spell book"
	desc = "Обучает заклинанию \"Мгновенные призывы\"."
	item_path = /obj/item/spellbook/oneuse/summonitem
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/sacredflame_spell_book
	name = "Книга заклинаний \"Священное пламя\""
	feedback_name = "Sacred flame spell book"
	desc = "Обучает заклинанию \"Священное пламя\"."
	item_path = /obj/item/spellbook/oneuse/sacredflame
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/goliath_dash_spell_book
	name = "Книга заклинаний \"Рывок голиафа\""
	feedback_name = "Goliath dash spell book"
	desc = "Обучает заклинанию \"Рывок голиафа\"."
	item_path = /obj/item/spellbook/oneuse/goliath_dash
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

/datum/spellbook_entry/item/watchers_look_spell_book
	name = "Книга заклинаний \"Взгляд наблюдателя\""
	feedback_name = "Watchers look spell book"
	desc = "Обучает заклинанию \"Взгляд наблюдателя\"."
	item_path = /obj/item/spellbook/oneuse/watchers_look
	category = SPELLBOOK_CATEGORY_SPELL_BOOKS
	cost = 1

// --- Weapons and Armors ---
/datum/spellbook_entry/item/battlemage
	name = "Броня боевого мага"
	feedback_name = "Battlemage Armour"
	desc = "Зачарованная броня, защищённая мощным щитом. Щит полностью поглощает шестнадцать атак, после чего навсегда истощается. Несмотря на внешний вид, броня НЕ защищает от космоса."
	item_path = /obj/item/storage/box/wizard/hardsuit
	limit = 1
	category = SPELLBOOK_CATEGORY_WEAPONS

/datum/spellbook_entry/item/battlemage_charge
	name = "Заряды брони боевого мага"
	feedback_name = "Battlemage Armour Charges"
	desc = "Мощная защитная руна, дающая броне боевого мага восемь дополнительных зарядов."
	item_path = /obj/item/storage/box/wizard/recharge
	category = SPELLBOOK_CATEGORY_WEAPONS
	cost = 1

/datum/spellbook_entry/item/mjolnir
	name = "Мьёльнир"
	feedback_name = "Mjolnir"
	desc = "Могучий молот, одолженный у Тора, бога грома. Он потрескивает едва сдерживаемой силой."
	item_path = /obj/item/twohanded/mjollnir
	category = SPELLBOOK_CATEGORY_WEAPONS

/datum/spellbook_entry/item/singularity_hammer
	name = "Молот сингулярности"
	feedback_name = "Singularity Hammer"
	desc = "Молот, создающий в точке удара чрезвычайно мощное гравитационное поле, притягивающее всё поблизости к месту удара."
	item_path = /obj/item/twohanded/singularityhammer
	category = SPELLBOOK_CATEGORY_WEAPONS

/datum/spellbook_entry/item/spellblade
	name = "Клинок заклинателя"
	feedback_name = "Spellblade"
	desc = "Смертоносное сочетание лени и жажды крови: этот клинок позволяет расчленять врагов без утомительных взмахов мечом."
	item_path = /obj/item/gun/magic/staff/spellblade
	category = SPELLBOOK_CATEGORY_WEAPONS

// --- Staves ---
/datum/spellbook_entry/item/staffdoor
	name = "Посох создания дверей"
	feedback_name = "Staff of Door Creation"
	desc = "Особый посох, превращающий твёрдый металл в изящные деревянные двери. Полезен для передвижения без иных средств. Не работает со стеклом."
	item_path = /obj/item/gun/magic/staff/door
	category = SPELLBOOK_CATEGORY_STAVES
	cost = 1

/datum/spellbook_entry/item/staffhealing
	name = "Посох исцеления"
	feedback_name = "Staff of Healing"
	desc = "Альтруистичный посох, способный исцелять хромых и поднимать мёртвых."
	item_path = /obj/item/gun/magic/staff/healing
	category = SPELLBOOK_CATEGORY_STAVES
	cost = 1

/datum/spellbook_entry/item/staffslipping
	name = "Посох скольжения"
	feedback_name = "Staff of Slipping"
	desc = "Посох, стреляющий магическими бананами. При попадании бананы либо подскальзывают цель, либо оглушают её. Удивительно надёжно!"
	item_path = /obj/item/gun/magic/staff/slipping
	category = SPELLBOOK_CATEGORY_STAVES
	cost = 1

/datum/spellbook_entry/item/staffanimation
	name = "Посох оживления"
	feedback_name = "Staff of Animation"
	desc = "Тайный посох, стреляющий сгустками потусторонней энергии, оживляющей неодушевлённые предметы. Магия не действует на машины."
	item_path = /obj/item/gun/magic/staff/animate
	category = SPELLBOOK_CATEGORY_STAVES

/datum/spellbook_entry/item/staffchange
	name = "Посох изменений"
	feedback_name = "Staff of Change"
	desc = "Артефакт, извергающий сгустки переливающейся энергии, заставляющей цель менять свою форму."
	item_path = /obj/item/gun/magic/staff/change
	category = SPELLBOOK_CATEGORY_STAVES
	is_ragin_restricted = TRUE

/datum/spellbook_entry/item/staffchaos
	name = "Посох хаоса"
	feedback_name = "Staff of Chaos"
	desc = "Своенравный инструмент, способный выпускать любую магию без всякой логики. Применять его к близким людям не рекомендуется."
	item_path = /obj/item/gun/magic/staff/chaos
	category = SPELLBOOK_CATEGORY_STAVES

// --- Summons ---
/datum/spellbook_entry/item/oozebottle
	name = "Бутылка слизи"
	feedback_name = "Bottle of Ooze"
	desc = "Бутылка с магически насыщенной слизью, пробуждающая всепоглощающего морфа, способного хитро маскироваться под любой предмет, с которым соприкасается, и даже применять простейшие заклинания. Осторожно: рацион морфа включает магов."
	item_path = /obj/item/antag_spawner/morph
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 3
	cost = 1

/datum/spellbook_entry/item/hugbottle
	name = "Бутылка щекотки"
	feedback_name = "Bottle of Tickles"
	desc = "Бутылка магически насыщенного веселья, запах которой при разбитии привлечёт милых межпространственных существ. Они похожи на демонов резни, но немного слабее и не убивают жертв навсегда, а помещают их в межпространственное обнимательное измерение, откуда освобождают после смерти демона. Хаотично, но в конечном счёте не смертельно. Реакция экипажа, впрочем, может быть очень разрушительной."
	item_path = /obj/item/antag_spawner/slaughter_demon/laughter
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 3
	cost = 1 // Non-destructive; it's just a jape, sibling!

/datum/spellbook_entry/item/bloodbottle
	name = "Бутылка крови"
	feedback_name = "Bottle of Blood"
	desc = "Бутылка магически насыщенной крови, запах которой при разбитии привлечёт межпространственных существ. Осторожно: существа, призванные магией крови, убивают без разбора, и вы сами можете стать жертвой."
	item_path = /obj/item/antag_spawner/slaughter_demon
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 3

/datum/spellbook_entry/item/shadowbottle
	name = "Бутылка теней"
	feedback_name = "Bottle of Shadows"
	desc = "Бутылка чистой тьмы, запах которой при разбитии привлечёт межпространственных существ. Осторожно: существа, призванные из теней, убивают без разбора, и вы сами можете стать жертвой."
	item_path = /obj/item/antag_spawner/slaughter_demon/shadow
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 3
	cost = 1 //Unless you blackout the station this ain't going to do much, wizard doesn't get NV, still dies easily to a group of 2 and it doesn't eat bodies.

/datum/spellbook_entry/item/pulsedemonbottle
	name = "Живая лампочка"
	feedback_name = "Living Lightbulb"
	desc = "Магически запечатанная лампочка, удерживающая существо из электричества. Осторожно: эти существа бьют током без разбора, и вы сами можете стать жертвой."
	item_path = /obj/item/antag_spawner/pulse_demon
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 3
	cost = 1 //Needs station power to live. Also can kill the wizard trivially in maints (get shock protection).

/datum/spellbook_entry/item/mayhembottle
	name = "Безумие в бутылке"
	feedback_name = "Mayhem in a Bottle"
	desc = "Бутылка магически насыщенной крови, запах которой ввергает всех поблизости в убийственную ярость."
	item_path = /obj/item/mayhem
	category = SPELLBOOK_CATEGORY_ARTEFACTS
	limit = 1

/datum/spellbook_entry/item/contract
	name = "Контракт подмастерья"
	feedback_name = "Contract of Apprenticeship"
	desc = "Магический контракт, привязывающий мага-ученика к вашей службе. Использование призовёт его к вам."
	item_path = /obj/item/contract/apprentice
	category = SPELLBOOK_CATEGORY_SUMMONS

/datum/spellbook_entry/item/tarotdeck
	name = "Колода хранителей"
	feedback_name = "Guardian Deck"
	desc = "Колода карт таро хранителей, способная привязать личного хранителя к вашему телу. Существует несколько видов хранителей, но все они переносят часть урона на вас. \
	Не стоит покупать её вместе с чем-либо, что может поменять ваше тело с чужим."
	item_path = /obj/item/guardiancreator
	category = SPELLBOOK_CATEGORY_SUMMONS
	limit = 1


// MARK: BLOCK 1.5: LOADOUTS

/datum/spellbook_entry/loadout
	name = "Стандартный набор"
	cost = 10
	category = SPELLBOOK_CATEGORY_STANDARD
	refundable = FALSE
	buy_word = "Призвать"
	var/list/items_path = list()
	var/list/spells_path = list()
	var/destroy_spellbook = FALSE //Destroy the spellbook when bought, for loadouts containing non-standard items/spells, otherwise wiz can refund spells


/datum/spellbook_entry/loadout/GetInfo()
	var/dat = ""
	dat += "<b>[name]</b>"
	if(cost > 0)
		dat += " Стоимость:[cost] очк[DECL_O_A_OV(cost)]<br>"
	else
		dat += " Бесплатно<br>"
	dat += "<i>[desc]</i><br>"
	return dat

/datum/spellbook_entry/loadout/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	if(destroy_spellbook)
		var/response = tgui_alert(user, "Набор \"[name]\" нельзя вернуть после покупки. Вы уверены, что хотите именно его?", "Возврата не будет!", list("Нет", "Да"))
		if(response != "Да")
			return FALSE
		to_chat(user, span_notice("[DECLENT_RU_CAP(book, NOMINATIVE)] рассыпается в прах, когда вы получаете заключённые в ней знания."))
		qdel(book)
	else if(length(items_path))
		var/response = tgui_alert(user, "В наборе \"[name]\" есть предметы, которые нельзя будет вернуть после покупки. Вы уверены, что хотите приобрести набор?", "Возврата не будет!", list("Нет", "Да"))
		if(response != "Да")
			return FALSE
	if(length(items_path))
		var/obj/item/storage/box/wizard/B = new(src)
		for(var/path in items_path)
			new path(B)
		user.put_in_hands(B)
	for(var/path in spells_path)
		var/datum/action/cooldown/spell/S = new path()
		LearnSpell(user, book, S)
	return TRUE


///////// MARK 2: PHYSICAL SPELLBOOK ITEM //////////

// MARK: BLOCK 2.1: BASE ITEM & INITIALIZATION

/obj/item/spellbook
	name = "spell book"
	desc = "Легендарная книга заклинаний, используемая могущественными магами."
	gender = FEMALE
	icon = 'icons/obj/library.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/library_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/library_righthand.dmi'
	icon_state = "spellbook"
	item_state = "spellbook"
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	/// If TRUE spellbook will not accept any refunds (demon's vial, morph's bottle etc.)
	var/skip_refunds = FALSE
	/// If TRUE the spellbook is tracked as an antagonist critical item.
	var/tracks_critical_item = TRUE
	var/uses = 10
	var/temp = null
	var/op = 1
	var/tab = null
	var/main_tab = null
	var/mob/living/carbon/human/owner
	var/list/datum/spellbook_entry/entries = list()
	var/list/categories = list()
	var/static/list/main_categories = list(SPELLBOOK_MAIN_CATEGORY_SPELLS, SPELLBOOK_MAIN_CATEGORY_ITEMS, SPELLBOOK_MAIN_CATEGORY_LOADOUTS)
	var/static/list/spell_categories = list(SPELLBOOK_CATEGORY_OFFENSIVE, SPELLBOOK_CATEGORY_DEFENSIVE, SPELLBOOK_CATEGORY_MOBILITY, SPELLBOOK_CATEGORY_ASSISTANCE, SPELLBOOK_CATEGORY_RITUALS)
	var/static/list/item_categories = list(SPELLBOOK_CATEGORY_ARTEFACTS, SPELLBOOK_CATEGORY_SPELL_BOOKS, SPELLBOOK_CATEGORY_WEAPONS, SPELLBOOK_CATEGORY_STAVES, SPELLBOOK_CATEGORY_SUMMONS)
	var/static/list/loadout_categories = list(SPELLBOOK_CATEGORY_STANDARD, SPELLBOOK_CATEGORY_UNIQUE)

/obj/item/spellbook/get_ru_names()
	return alist(
		NOMINATIVE = "книга заклинаний",
		GENITIVE = "книги заклинаний",
		DATIVE = "книге заклинаний",
		ACCUSATIVE = "книгу заклинаний",
		INSTRUMENTAL = "книгой заклинаний",
		PREPOSITIONAL = "книге заклинаний",
	)

/obj/item/spellbook/proc/create_spellbook()
	var/entry_types = subtypesof(/datum/spellbook_entry) - /datum/spellbook_entry/item - /datum/spellbook_entry/summon - /datum/spellbook_entry/loadout
	for(var/T in entry_types)
		var/datum/spellbook_entry/E = new T
		if(GAMEMODE_IS_RAGIN_MAGES && E.is_ragin_restricted)
			qdel(E)
			continue
		entries |= E
		categories |= E.category

	main_tab = main_categories[1]
	tab = categories[1]

/obj/item/spellbook/Initialize(mapload)
	. = ..()
	if(tracks_critical_item)
		AddElement(/datum/element/antagonist_critical_item, "Wizard")
	create_spellbook()

/obj/item/spellbook/magic_charge_act(mob/user)
	. = RECHARGE_SUCCESSFUL|RECHARGE_BURNOUT

	to_chat(user, span_caution("На обложке проступают светящиеся красные буквы..."))
	to_chat(user, span_warning(pick("ХОРОШАЯ ПОПЫТКА, НО НЕТ!", \
				"УМНО, НО НЕДОСТАТОЧНО УМНО!", \
				"ИМЕННО ИЗ-ЗА ТАКОЙ НАГЛОЙ ХИТРОСТИ МЫ И ПРИНЯЛИ ВАШУ ЗАЯВКУ!", \
				"МИЛО!", \
				"ВЫ ЖЕ НЕ ДУМАЛИ, ЧТО ВСЁ БУДЕТ ТАК ПРОСТО?")))


// MARK: BLOCK 2.2: ITEM/SPELL REFUND

/obj/item/spellbook/attackby(obj/item/I, mob/living/user, params)
	if(user.a_intent == INTENT_HARM || skip_refunds)
		return ..()

	if(istype(I, /obj/item/contract/apprentice))
		add_fingerprint(user)
		var/obj/item/contract/apprentice/contract = I
		if(contract.used)
			to_chat(user, span_warning("Контракт уже использован, вернуть очки не получится!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы вкладываете контракт обратно в книгу заклинаний, возвращая свои очки."))
		uses += 2
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/guardiancreator))
		add_fingerprint(user)
		var/obj/item/guardiancreator/guardian = I
		if(guardian.used)
			to_chat(user, span_warning("Колода карт таро уже использована, вернуть очки не получится!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы вкладываете колоду карт таро обратно в книгу заклинаний, возвращая свои очки."))
		uses += 2
		for(var/datum/spellbook_entry/item/tarotdeck/deck in entries)
			if(!isnull(deck.limit))
				deck.limit++
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/antag_spawner/slaughter_demon))
		add_fingerprint(user)
		to_chat(user, span_notice("Поразмыслив, вы решаете, что призывать демона — плохая идея. Очки возвращены."))
		switch(I.type)
			if(/obj/item/antag_spawner/slaughter_demon/laughter)
				uses += 1
				for(var/datum/spellbook_entry/item/hugbottle/bottle in entries)
					if(!isnull(bottle.limit))
						bottle.limit++
			if(/obj/item/antag_spawner/slaughter_demon/shadow)
				uses += 1
				for(var/datum/spellbook_entry/item/shadowbottle/bottle in entries)
					if(!isnull(bottle.limit))
						bottle.limit++
			else
				uses += 2
				for(var/datum/spellbook_entry/item/bloodbottle/bottle in entries)
					if(!isnull(bottle.limit))
						bottle.limit++
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/antag_spawner/morph))
		add_fingerprint(user)
		to_chat(user, span_notice("Поразмыслив, вы решаете, что будить морфа — плохая идея. Очки возвращены."))
		uses += 1
		for(var/datum/spellbook_entry/item/oozebottle/bottle in entries)
			if(!isnull(bottle.limit))
				bottle.limit++
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/spellbook/attack_self(mob/user as mob)
	if(!owner)
		to_chat(user, span_notice("Вы привязываете книгу заклинаний к себе."))
		owner = user
		if(user.mind)
			set_antagonist_critical_item_owner(src, user.mind)
		return
	if(user != owner)
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] не признаёт вас своим владельцем и отказывается открываться!"))
		return

	ui_interact(user)


// MARK: BLOCK 2.3: TGUI

/obj/item/spellbook/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Spellbook", name)
		ui.open()

/obj/item/spellbook/ui_data(mob/user)
	var/list/data = list()

	data["points"] = uses

	data["main_categories"] = main_categories
	data["spell_categories"] = spell_categories
	data["item_categories"] = item_categories
	data["loadout_categories"] = loadout_categories

	var/list/all_entries = list()
	for(var/i in 1 to length(entries))
		var/datum/spellbook_entry/entry = entries[i]
		var/list/entry_data = list()

		entry_data["name"] = entry.name
		entry_data["category"] = entry.category
		entry_data["cost"] = entry.cost
		entry_data["buy_word"] = entry.buy_word
		entry_data["refundable"] = entry.refundable
		entry_data["index"] = i

		entry_data["can_buy"] = entry.CanBuy(user, src)
		entry_data["can_refund"] = entry.CanRefund(user, src)

		if(entry.spell)
			entry_data["desc"] = entry.spell.desc + entry.desc
			entry_data["cooldown"] = entry.spell.cooldown_time / 10
			entry_data["clothes_req"] = entry.spell.spell_requirements & SPELL_REQUIRES_WIZARD_GARB
		else
			entry_data["desc"] = entry.desc
			entry_data["cooldown"] = null
			entry_data["clothes_req"] = null

		if(istype(entry, /datum/spellbook_entry/item))
			var/datum/spellbook_entry/item/item_entry = entry
			entry_data["item_path"] = "[item_entry.item_path]"

		all_entries += list(entry_data)

	data["entries"] = all_entries
	return data

#define SPELLBOOK_ACTION_BUY "buy"
#define SPELLBOOK_ACTION_REFUND "refund"

/obj/item/spellbook/ui_act(action, list/params)
	if(..())
		return

	var/mob/living/carbon/human/user = usr
	if(!ishuman(user) || !owner || user != owner)
		return

	if(user.mind && user.mind.special_role == SPECIAL_ROLE_WIZARD_APPRENTICE)
		to_chat(user, span_warning("Если вас поймают за подглядыванием в книгу заклинаний наставника, вас, скорее всего, исключат из Академии магии. Лучше не надо."))
		return

	switch(action)
		if(SPELLBOOK_ACTION_BUY)
			var/idx = params["index"]
			if(!idx || idx > length(entries))
				return
			var/datum/spellbook_entry/entry = entries[idx]
			if(!entry || !entry.CanBuy(user, src))
				return
			if(!entry.Buy(user, src))
				return
			if(entry.limit)
				entry.limit--
			uses -= entry.cost
			. = TRUE

		if(SPELLBOOK_ACTION_REFUND)
			var/idx = params["index"]
			if(!idx || idx > length(entries))
				return
			var/datum/spellbook_entry/entry = entries[idx]
			if(!entry || !entry.refundable)
				return
			var/result = entry.Refund(user, src)
			if(result <= 0)
				return
			if(!isnull(entry.limit))
				entry.limit += result
			uses += result
			. = TRUE

#undef SPELLBOOK_ACTION_BUY
#undef SPELLBOOK_ACTION_REFUND

// MARK 3: SINGLE USE SPELLBOOKS

// MARK: BLOCK 3.1: BASE CLASS & CORE LOGIC

/obj/item/spellbook/oneuse
	var/datum/action/cooldown/spell/spell_type = /datum/action/cooldown/spell/aoe/magic_missile //just a placeholder to avoid runtimes if someone spawned the generic
	var/datum/action/cooldown/spell/spell = null
	var/spellname = "sandbox"
	var/spellname_ru = "всякого"
	var/used = 0
	skip_refunds = TRUE
	tracks_critical_item = FALSE
	name = "spellbook of "
	uses = 1
	desc = "Эту шаблонную книгу заклинаний не должно было видеть ни одно живое существо..."

/obj/item/spellbook/oneuse/get_ru_names()
	return alist(
		NOMINATIVE = "гримуар [spellname_ru]",
		GENITIVE = "гримуара [spellname_ru]",
		DATIVE = "гримуару [spellname_ru]",
		ACCUSATIVE = "гримуар [spellname_ru]",
		INSTRUMENTAL = "гримуаром [spellname_ru]",
		PREPOSITIONAL = "гримуаре [spellname_ru]",
	)

/obj/item/spellbook/oneuse/magic_charge_act(mob/user)
	. = NONE

	if(!used)
		return

	used = FALSE
	. |= RECHARGE_SUCCESSFUL

	if(prob(80))
		visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] загорается!"))
		user.temporarily_remove_item_from_inventory(src)
		qdel(src)
		. |= RECHARGE_BURNOUT

/obj/item/spellbook/oneuse/Initialize(mapload)
	. = ..()
	name += spellname

/obj/item/spellbook/oneuse/attack_self(mob/user)
	spell = new spell_type()
	for(var/datum/action/cooldown/spell/knownspell in user.mind.spell_list)
		if(knownspell.type == spell_type)
			if(user.mind)
				if(user.mind.special_role == SPECIAL_ROLE_WIZARD_APPRENTICE || user.mind.special_role == SPECIAL_ROLE_WIZARD)
					to_chat(user, span_notice("В вашем разуме находится намного больше информации об этом заклинании, чем написано в этой хлипкой инструкции."))
				else
					user.balloon_alert(user, "уже прочитано!")
			return
	if(used)
		recoil(user)
	else
		user.mind.AddSpell(spell)
		to_chat(user, span_notice("Вы пробегаетесь взглядом по страницам таинственной книги. Внезапно вы осознаёте, что изучили заклинание [spellname_ru]!"))
		add_misc_logs(user, "learned the spell [spellname] ([spell])")
		onlearned(user)

/obj/item/spellbook/oneuse/proc/recoil(mob/user)
	user.visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] загорается чёрным светом!"))

/obj/item/spellbook/oneuse/proc/onlearned(mob/user)
	used = 1
	user.visible_message(span_caution("[DECLENT_RU_CAP(src, NOMINATIVE)] на мгновение загорается чёрным светом!"))


// MARK: BLOCK 3.2: SPECIFIC ONEUSE BOOKS

/obj/item/spellbook/oneuse/fireball
	spell_type = /datum/action/cooldown/spell/pointed/projectile/fireball
	spellname = "fireball"
	spellname_ru = "Огненного шара"
	icon_state = "bookfireball"
	item_state = "bookfireball"
	desc = "На ощупь эта книга достаточно тёплая."

/obj/item/spellbook/oneuse/fireball/recoil(mob/user as mob)
	..()
	explosion(user.loc, devastation_range = -1, heavy_impact_range = 0, light_impact_range = 2, flash_range = 3, adminlog = FALSE, flame_range = 2, cause = "Recoiled fireball book")
	qdel(src)

/obj/item/spellbook/oneuse/smoke
	spell_type = /datum/action/cooldown/spell/smoke
	spellname = "smoke"
	spellname_ru = "Дыма"
	icon_state = "booksmoke"
	item_state = "booksmoke"
	desc = "Эта книга переполнена тёмными искусствами."

/obj/item/spellbook/oneuse/smoke/recoil(mob/user as mob)
	..()
	to_chat(user, span_caution("Ваш живот начинает урчать..."))
	user.adjust_nutrition(-200)

/obj/item/spellbook/oneuse/blind
	spell_type = /datum/action/cooldown/spell/aoe/blind
	spellname = "blind"
	spellname_ru = "Слепоты"
	icon_state = "bookblind"
	item_state = "bookblind"
	desc = "Как ни посмотри, эта книга остаётся размытой в ваших глазах."

/obj/item/spellbook/oneuse/blind/recoil(mob/user)
	..()
	if(isliving(user))
		var/mob/living/L = user
		to_chat(user, span_warningbig("Вы слепните!"))
		L.EyeBlind(20 SECONDS)

/obj/item/spellbook/oneuse/mindswap
	spell_type = /datum/action/cooldown/spell/pointed/mindswap
	spellname = "mindswap"
	spellname_ru = "Подмены сознания"
	icon_state = "bookmindswap"
	item_state = "bookmindswap"
	desc = "Обложка этой книги выглядит нетронутой, хотя её страницы выглядят изношенными и истрёпанными."
	var/mob/stored_swap = null  //Used in used book recoils to store an identity for mindswaps

/obj/item/spellbook/oneuse/mindswap/get_ru_names_cached()
	return get_ru_names()

/obj/item/spellbook/oneuse/mindswap/onlearned()
	spellname = pick("fireball","smoke","blind","forcewall","knock","horses","charge")
	name_change(spellname)
	icon_state = "book[spellname]"
	item_state = "book[spellname]"
	..()

/obj/item/spellbook/oneuse/mindswap/proc/name_change(spellname)
	switch(spellname)
		if("fireball")
			spellname_ru = "Огненного шара"
		if("smoke")
			spellname_ru = "Дыма"
		if("blind")
			spellname_ru = "Слепоты"
		if("forcewall")
			spellname_ru = "Силового барьера"
		if("knock")
			spellname_ru = "Стука"
		if("horses")
			spellname_ru = "Проклятия лошадиноголового"
		if("charge")
			spellname_ru = "Заряда"

	name = "spellbook of [spellname]" //Note, desc doesn't change by design

	if(!ru_names)
		ru_names = get_ru_names() // Use normal proc, to mimic normal book

/obj/item/spellbook/oneuse/mindswap/recoil(mob/user)
	..()
	if(stored_swap in GLOB.dead_mob_list)
		stored_swap = null
	if(!stored_swap)
		stored_swap = user
		to_chat(user, span_warning("На секунду вы поймали чувство, будто больше не знаете, кто вы такой."))
		return
	if(stored_swap == user)
		to_chat(user, span_notice("Вы пялитесь на страницы книги ещё некоторое время, но вдруг осознаёте, что в ней закончилась полезная для изучения информация..."))
		return

	var/datum/action/cooldown/spell/pointed/mindswap/swapper = new ()
	swapper.owner = user
	swapper.cast(stored_swap)

	to_chat(stored_swap, span_warning("Внезапно вы оказываетесь где-то... и кем-то?!"))
	to_chat(user, span_warning("Внезапно вы вновь ловите себя смотрящим на страницы [declent_ru(GENITIVE)]... Где вы, и кто вы?!"))
	stored_swap = null

/obj/item/spellbook/oneuse/forcewall
	spell_type = /datum/action/cooldown/spell/forcewall
	spellname = "forcewall"
	spellname_ru = "Силового барьера"
	icon_state = "bookforcewall"
	item_state = "bookforcewall"
	desc = "На обложке этой книги всё кричит о любви к мимам."

/obj/item/spellbook/oneuse/forcewall/recoil(mob/user as mob)
	..()
	to_chat(user, span_warning("Внезапно вы ощущаете твёрдость своего тела!"))
	var/obj/structure/closet/statue/S = new /obj/structure/closet/statue(user.loc, user)
	S.timer = 30
	user.drop_from_active_hand()

/obj/item/spellbook/oneuse/knock
	spell_type = /datum/action/cooldown/spell/aoe/knock
	spellname = "knock"
	spellname_ru = "Стука"
	icon_state = "bookknock"
	item_state = "bookknock"
	desc = "Эту книгу тяжело держать закрытой."

/obj/item/spellbook/oneuse/knock/recoil(mob/living/user)
	..()
	to_chat(user, span_warning("Вы сбиты с ног!"))
	user.Weaken(40 SECONDS)

/obj/item/spellbook/oneuse/horsemask
	spell_type = /datum/action/cooldown/spell/pointed/horsemask
	spellname = "horses"
	spellname_ru = "Проклятия лошадиноголового"
	icon_state = "bookhorses"
	item_state = "bookhorses"
	desc = "В этой книге больше лошадиных сил, чем во всех челноках в обозримой вселенной."

/obj/item/spellbook/oneuse/horsemask/recoil(mob/living/carbon/user)
	if(ishuman(user))
		to_chat(user, span_userdanger("ЛОШ'АДЬ ПРОБУДИЛАСЬ!"))
		var/obj/item/clothing/mask/horsehead/magichead = new /obj/item/clothing/mask/horsehead
		ADD_TRAIT(magichead, TRAIT_NODROP, CURSED_ITEM_TRAIT(magichead.type))
		magichead.item_flags |= DROPDEL //curses!
		magichead.flags_inv &= ~HIDENAME  //so you can still see their face
		magichead.voicechange = TRUE  //NEEEEIIGHH
		if(!user.drop_item_ground(user.wear_mask))
			qdel(user.wear_mask)
		user.equip_to_slot_or_del(magichead, ITEM_SLOT_MASK)
		qdel(src)
	else
		to_chat(user, span_notice("АЗЪ глаголати​ ​ИГО​-​ГО​!"))

/obj/item/spellbook/oneuse/charge
	spell_type = /datum/action/cooldown/spell/charge
	spellname = "charging"
	spellname_ru = "Заряда"
	icon_state = "bookcharge"
	item_state = "bookcharge"
	desc = "Эта книга на 100% состоит из постпотребительской магии."

/obj/item/spellbook/oneuse/charge/recoil(mob/user)
	..()
	to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] начинает нагреваться!"))
	empulse(src, 1, 1)

/obj/item/spellbook/oneuse/summonitem
	spell_type = /datum/action/cooldown/spell/summon_item
	spellname = "instant summons"
	spellname_ru = "Мгновенных призывов"
	icon_state = "booksummons"
	item_state = "booksummons"
	desc = "Эта книга яркая и броская, её очень трудно не заметить."

/obj/item/spellbook/oneuse/summonitem/recoil(mob/user)
	..()
	to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] внезапно исчезает!"))
	qdel(src)

/obj/item/spellbook/oneuse/fake_gib
	spell_type = /datum/action/cooldown/spell/touch/fake_disintegrate
	spellname = "disintegrate"
	spellname_ru = "Дезинтегрирования"
	icon_state = "bookfireball"
	item_state = "bookfireball"
	desc = "При прикосновении к этой книге у вас складывается чувство, будто она способна разорвать что угодно на мелкие кусочки."

/obj/item/spellbook/oneuse/sacredflame
	spell_type = /datum/action/cooldown/spell/aoe/sacred_flame
	spellname = "sacred flame"
	spellname_ru = "Священного пламени"
	icon_state = "booksacredflame"
	item_state = "booksacredflame"
	desc = "Эта книга призывает вас стать единым с пламенем, сжигающим изнутри... И позвать остальных присоединиться к вам."

/obj/item/spellbook/oneuse/goliath_dash
	spell_type = /datum/action/cooldown/spell/pointed/goliath_dash
	spellname = "goliath dash"
	spellname_ru = "Рывка голиафа"
	icon_state = "bookgoliathdash"
	item_state = "bookgoliathdash"
	desc = "Эта книга достаточно горяча, а щупальца, что лезут из неё, извиваются и держат ваши руки."

/obj/item/spellbook/oneuse/watchers_look
	spell_type =/datum/action/cooldown/spell/pointed/projectile/watchers_look
	spellname = "watcher's look"
	spellname_ru = "Взгляда наблюдателя"
	icon_state = "bookwatcherlook"
	item_state = "bookwatcherlook"
	desc = "Глаз на обложке следит за вашим взглядом..."


// MARK: BLOCK 3.3: RANDOM BOOK

/obj/item/spellbook/oneuse/random
	icon_state = "random_book"

/obj/item/spellbook/oneuse/random/create_spellbook()
	. = ..()
	var/static/list/banned_spells = typesof(
		/obj/item/spellbook/oneuse/mime,
		/obj/item/spellbook/oneuse/emp/used,
		/obj/item/spellbook/oneuse/fake_gib,
	)
	var/real_type = pick(subtypesof(/obj/item/spellbook/oneuse) - banned_spells)
	new real_type(loc)
	qdel(src)

// MARK: BLOCK 3.4: MIME BOOKS

/obj/item/spellbook/oneuse/mime
	spell_type  = /datum/action/cooldown/spell/forcewall/mime
	spellname = "Невидимая стена"
	name = "Miming Manual"
	desc = "В книге представлены разнообразные фотографии, на которых запечатлены мимы в процессе выступления, а также несколько иллюстрированных руководств."
	icon_state = "bookmime"
	item_state = "bookmime"

/obj/item/spellbook/oneuse/mime/get_ru_names()
	return alist(
		NOMINATIVE = "руководство по пантомимам",
		GENITIVE = "руководства по пантомимам",
		DATIVE = "руководству по пантомимам",
		ACCUSATIVE = "руководство по пантомимам",
		INSTRUMENTAL = "руководством по пантомимам",
		PREPOSITIONAL = "руководстве по пантомимам",
	)

/obj/item/spellbook/oneuse/mime/attack_self(mob/user)
	if(!user.mind)
		return
	for(var/datum/action/cooldown/spell/spell as anything in user.mind.spell_list)
		if(spell.type == spell_type)
			balloon_alert(user, "вы уже знаете это!")
			return
	if(used)
		recoil(user)
	else
		user.mind.AddSpell(new spell_type)
		to_chat(user, span_notice("Вы впитываете в себя содержимое книги, приобретая новую способность — <b>\"[spellname]\"</b>!"))
		user.create_log(MISC_LOG, "learned the spell [spellname]")
		user.create_attack_log("<font color='orange'>[key_name(user)] learned the spell [spellname].</font>")
		onlearned(user)

/obj/item/spellbook/oneuse/mime/recoil(mob/user)
	to_chat(user, span_notice("Вы пролистываете страницы, но не находите ничего интересного для себя."))

/obj/item/spellbook/oneuse/mime/onlearned(mob/user)
	used = TRUE
	if(!locate(/datum/action/cooldown/spell/mime) in user.mind.spell_list) //add vow of silence if not known by user
		user.mind.AddSpell(new /datum/action/cooldown/spell/mime)
		to_chat(user, span_notice("Вы узнали, как применять обет молчания в своих представлениях."))

/obj/item/spellbook/oneuse/mime/fingergun
	spell_type = /datum/action/cooldown/spell/conjure_item/fingergun
	spellname = "Пальцы-пистолеты"
	desc = "Содержит изображения оружия, а также способы его имитации с помощью пантомим."

/obj/item/spellbook/oneuse/mime/fingergun/fake
	spell_type = /datum/action/cooldown/spell/conjure_item/fingergun/fake

/obj/item/spellbook/oneuse/mime/greaterwall
	spell_type = /datum/action/cooldown/spell/forcewall/greater/mime
	spellname = "Великая Невидимая стена"
	desc = "Содержит изображения выдающихся сооружений, которые оставили след в истории человечества."

/datum/spellbook_entry/item/plague_talisman
	name = "Пять чумных талисманов"
	desc = "Особые гравированные руны, используемые для поднятия мёртвых в виде поражённых чумой одушевлённых трупов."
	item_path = /obj/item/storage/belt/plague_talisman
	category = SPELLBOOK_CATEGORY_ARTEFACTS
	cost = 1

/datum/spellbook_entry/item/plague_talisman/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	. = ..()
	if(.)
		user.add_language(LANGUAGE_ZOMBIE)
