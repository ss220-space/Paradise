/obj/item/organ/internal/xenos
	origin_tech = "biotech=5"
	icon_state = null
	tough = TRUE
	sterile = TRUE
	/// List of all powers carbon will get from inserted organ.
	var/list/alien_powers

/**
 * This adds and removes alien spells upon addition, if a noncarbon tries to do this well... I blame adminbus
 */
/obj/item/organ/internal/xenos/insert(mob/living/carbon/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(!..())
		return FALSE
	if(length(alien_powers))
		for(var/power_to_add in alien_powers)
			user.AddSpell(new power_to_add)
	return TRUE

/obj/item/organ/internal/xenos/remove(mob/living/carbon/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(length(alien_powers))
		for(var/power_to_remove in alien_powers)
			var/datum/action/cooldown/spell/actual_spell = locate(power_to_remove) in user.actions
			if(actual_spell)
				actual_spell.Remove(user)
	. = ..()

/obj/item/organ/internal/xenos/prepare_eat()
	var/obj/object = ..()
	object.reagents.add_reagent("sacid", 10)
	return object

//XENOMORPH ORGANS
/obj/item/organ/internal/brain/xeno
	name = "xenomorph brain"
	desc = "Основной орган центральной нервной системы гуманоида. Фактически, именно здесь и находится разум. Этот принадлежал ксеноморфу."
	icon_state = "brain-x"
	origin_tech = "biotech=6"
	mmi_icon = 'icons/mob/alien.dmi'
	mmi_icon_state = "AlienMMI"

/obj/item/organ/internal/brain/xeno/get_ru_names()
	return alist(
		NOMINATIVE = "мозг человека",
		GENITIVE = "мозга человека",
		DATIVE = "мозгу человека",
		ACCUSATIVE = "мозг человека",
		INSTRUMENTAL = "мозгом человека",
		PREPOSITIONAL = "мозге человека",
	)

/obj/item/organ/internal/xenos/plasmavessel
	name = "xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. "
	gender = FEMALE
	icon_state = "plasma"
	w_class = WEIGHT_CLASS_NORMAL
	origin_tech = "biotech=5;plasmatech=4"
	slot = INTERNAL_ORGAN_PLASMAVESSEL
	alien_powers = list(/datum/action/cooldown/spell/conjure/plant_weeds, /datum/action/cooldown/spell/touch/transfer_plasma)
	/// Used as a marker for hud updates on Life(). Ridiculous initial value required to update hud on organ insertion.
	var/old_plasma_amount = 9999
	/// Current amount of plasma.
	var/stored_plasma = 0
	/// Maximum vessel capacity.
	var/max_plasma = 500
	/// Gained heal amount per Life() cycle, while on weeds.
	var/heal_rate = 7.5
	/// Gained passive heal amount per Life() cycle.
	var/passive_heal_rate = 1
	/// Gained plasma amount per Life() cycle.
	var/plasma_rate = 10
	/// Plasma regeneration splitter (external to the resin zone) for non-hunters.
	var/off_weed_plasma_divisor = 20
	/// A plasma threshold below which regeneration occurs outside of the resin zone for non-hunters.
	var/off_weed_plasma_threshold = 50

/obj/item/organ/internal/xenos/plasmavessel/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа ксеноморфа",
		GENITIVE = "плазменной железы ксеноморфа",
		DATIVE = "плазменной железе ксеноморфа",
		ACCUSATIVE = "плазменную железу ксеноморфа",
		INSTRUMENTAL = "плазменной железой ксеноморфа",
		PREPOSITIONAL = "плазменной железе ксеноморфа",
	)

/obj/item/organ/internal/xenos/plasmavessel/queen
	name = "bloated xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала королеве."
	icon_state = "plasma_large"
	origin_tech = "biotech=6;plasmatech=4"
	max_plasma = 750
	stored_plasma = 300
	plasma_rate = 30
	alien_powers = list(/datum/action/cooldown/spell/conjure/plant_weeds/queen, /datum/action/cooldown/spell/touch/transfer_plasma)

/obj/item/organ/internal/xenos/plasmavessel/queen/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа королевы ксеноморфов",
		GENITIVE = "плазменной железы королевы ксеноморфов",
		DATIVE = "плазменной железе королевы ксеноморфов",
		ACCUSATIVE = "плазменную железу королевы ксеноморфов",
		INSTRUMENTAL = "плазменной железой королевы ксеноморфов",
		PREPOSITIONAL = "плазменной железе королевы ксеноморфов",
	)

/obj/item/organ/internal/xenos/plasmavessel/praetorian
	name = "huge xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала преторианцу."
	icon_state = "plasma_large"
	max_plasma = 550
	stored_plasma = 100
	plasma_rate = 15

/obj/item/organ/internal/xenos/plasmavessel/praetorian/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа преторианца",
		GENITIVE = "плазменной железы преторианца",
		DATIVE = "плазменной железе преторианца",
		ACCUSATIVE = "плазменную железу преторианца",
		INSTRUMENTAL = "плазменной железой преторианца",
		PREPOSITIONAL = "плазменной железе преторианца",
	)

/obj/item/organ/internal/xenos/plasmavessel/drone
	name = "large xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала дрону."
	icon_state = "plasma_large"
	max_plasma = 500
	stored_plasma = 200
	plasma_rate = 25

/obj/item/organ/internal/xenos/plasmavessel/drone/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа дрона",
		GENITIVE = "плазменной железы дрона",
		DATIVE = "плазменной железе дрона",
		ACCUSATIVE = "плазменную железу дрона",
		INSTRUMENTAL = "плазменной железой дрона",
		PREPOSITIONAL = "плазменной железе дрона",
	)

/obj/item/organ/internal/xenos/plasmavessel/drone/resin_drone
	name = "enhanced xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала смоляному дрону."
	max_plasma = 700
	stored_plasma = 300
	plasma_rate = 35

/obj/item/organ/internal/xenos/plasmavessel/drone/resin_drone/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа смоляного рабочего",
		GENITIVE = "плазменной железы смоляного рабочего",
		DATIVE = "плазменной железе смоляного рабочего",
		ACCUSATIVE = "плазменную железу смоляного рабочего",
		INSTRUMENTAL = "плазменной железой смоляного рабочего",
		PREPOSITIONAL = "плазменной железе смоляного рабочего",
	)

/obj/item/organ/internal/xenos/plasmavessel/sentinel
	name = "medium xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала стражу."
	max_plasma = 450
	stored_plasma = 100
	plasma_rate = 25

/obj/item/organ/internal/xenos/plasmavessel/sentinel/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа стража",
		GENITIVE = "плазменной железы стража",
		DATIVE = "плазменной железе стража",
		ACCUSATIVE = "плазменную железу стража",
		INSTRUMENTAL = "плазменной железой стража",
		PREPOSITIONAL = "плазменной железе стража",
	)

/obj/item/organ/internal/xenos/plasmavessel/hunter
	name = "small xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала охотнику."
	icon_state = "plasma_tiny"
	max_plasma = 150
	stored_plasma = 100

/obj/item/organ/internal/xenos/plasmavessel/hunter/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа охотника",
		GENITIVE = "плазменной железы охотника",
		DATIVE = "плазменной железе охотника",
		ACCUSATIVE = "плазменную железу охотника",
		INSTRUMENTAL = "плазменной железой охотника",
		PREPOSITIONAL = "плазменной железе охотника",
	)

/obj/item/organ/internal/xenos/plasmavessel/larva
	name = "tiny xeno plasma vessel"
	desc = "Орган, ответственный за секрецию плазмы в организме ксеноморфа. Эта принадлежала лярве."
	icon_state = "plasma_tiny"
	max_plasma = 100
	alien_powers = list()

/obj/item/organ/internal/xenos/plasmavessel/larva/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная железа лярвы",
		GENITIVE = "плазменной железы лярвы",
		DATIVE = "плазменной железе лярвы",
		ACCUSATIVE = "плазменную железу лярвы",
		INSTRUMENTAL = "плазменной железой лярвы",
		PREPOSITIONAL = "плазменной железе лярвы",
	)

/obj/item/organ/internal/xenos/plasmavessel/prepare_eat()
	var/obj/S = ..()
	S.reagents.add_reagent("plasma", stored_plasma/10)
	return S

/obj/item/organ/internal/xenos/plasmavessel/on_life()
	if(!owner)
		return
	if(owner.on_fire)
		return

	update_hud()

	var/heal_amt = passive_heal_rate
	var/plasma_amt = 0
	var/on_alien_weeds = locate(/obj/structure/alien/weeds) in owner.loc
	if(on_alien_weeds)
		if(owner.health >= owner.maxHealth)
			plasma_amt = plasma_rate
		else
			heal_amt += heal_rate
			plasma_amt = plasma_rate/2
	else
		if(isalienhunter(owner))
			if(stored_plasma < 50)
				plasma_amt = plasma_rate / 10
		else if(stored_plasma < off_weed_plasma_threshold)
			plasma_amt = plasma_rate / off_weed_plasma_divisor

	if(on_alien_weeds && owner.has_status_effect(/datum/status_effect/xeno_pheromone/recovery))
		heal_amt *= 1.5
		plasma_amt *= 1.25

	if(!isalien(owner))
		heal_amt *= 0.2

	var/update = NONE
	update |= owner.heal_overall_damage(heal_amt, heal_amt, updating_health = FALSE)
	update |= owner.heal_damages(oxy = heal_amt, clone = heal_amt, updating_health = FALSE)
	if(update)
		owner.updatehealth()

	owner.adjust_alien_plasma(plasma_amt)
	update_hud()

/obj/item/organ/internal/xenos/plasmavessel/proc/update_hud()
	if(old_plasma_amount != stored_plasma)
		old_plasma_amount = stored_plasma
		owner.update_plasma_display(owner)

/obj/item/organ/internal/xenos/acidgland
	name = "xeno acid gland"
	desc = "Орган, ответственный за секрецию кислоты в организме ксеноморфа."
	gender = FEMALE
	icon_state = "acid"
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_ACIDGLAND
	origin_tech = "biotech=5;materials=2;combat=2"
	alien_powers = list(/datum/action/cooldown/spell/touch/corrosive_acid_spit)

/obj/item/organ/internal/xenos/acidgland/get_ru_names()
	return alist(
		NOMINATIVE = "кислотная железа",
		GENITIVE = "кислотной железы",
		DATIVE = "кислотной железе",
		ACCUSATIVE = "кислотную железу",
		INSTRUMENTAL = "кислотной железой",
		PREPOSITIONAL = "кислотной железе",
	)

/obj/item/organ/internal/xenos/acidgland/sentinel
	name = "medium xeno acid gland"
	desc = "Орган, ответственный за секрецию кислоты в организме ксеноморфа. Эта принадлежала стражу."
	alien_powers = list(/datum/action/cooldown/spell/touch/corrosive_acid_spit/sentinel)

/obj/item/organ/internal/xenos/acidgland/sentinel/get_ru_names()
	return alist(
		NOMINATIVE = "кислотная железа стража",
		GENITIVE = "кислотной железы стража",
		DATIVE = "кислотной железе стража",
		ACCUSATIVE = "кислотную железу стража",
		INSTRUMENTAL = "кислотной железой стража",
		PREPOSITIONAL = "кислотной железе стража",
	)

/obj/item/organ/internal/xenos/acidgland/praetorian
	name = "massive xeno acid gland"
	desc = "Орган, ответственный за секрецию кислоты в организме ксеноморфа. Эта принадлежала преторианцу."
	alien_powers = list(/datum/action/cooldown/spell/touch/corrosive_acid_spit/praetorian)

/obj/item/organ/internal/xenos/acidgland/praetorian/get_ru_names()
	return alist(
		NOMINATIVE = "кислотная железа преторианца",
		GENITIVE = "кислотной железы преторианца",
		DATIVE = "кислотной железе преторианца",
		ACCUSATIVE = "кислотную железу преторианца",
		INSTRUMENTAL = "кислотной железой преторианца",
		PREPOSITIONAL = "кислотной железе преторианца",
	)

/obj/item/organ/internal/xenos/acidgland/queen
	name = "royal xeno acid gland"
	desc = "Орган, ответственный за секрецию кислоты в организме ксеноморфа. Эта принадлежала королеве ксеноморфов."
	alien_powers = list(/datum/action/cooldown/spell/touch/corrosive_acid_spit/queen)

/obj/item/organ/internal/xenos/acidgland/queen/get_ru_names()
	return alist(
		NOMINATIVE = "кислотная железа королевы ксеноморфов",
		GENITIVE = "кислотной железы королевы ксеноморфов",
		DATIVE = "кислотной железе королевы ксеноморфов",
		ACCUSATIVE = "кислотную железу королевы ксеноморфов",
		INSTRUMENTAL = "кислотной железой королевы ксеноморфов",
		PREPOSITIONAL = "кислотной железе королевы ксеноморфов",
	)

/obj/item/organ/internal/xenos/hivenode
	name = "xeno hive node"
	desc = "Орган, ответственный за телепатическую связь с ульем ксеноморфов."
	icon_state = "hivenode"
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_HIVENODE
	origin_tech = "biotech=5;magnets=4;bluespace=3"
	w_class = WEIGHT_CLASS_TINY
	alien_powers = list(/datum/action/cooldown/spell/pointed/xeno_whisper)

/obj/item/organ/internal/xenos/hivenode/get_ru_names()
	return alist(
		NOMINATIVE = "узел улья ксеноморфов",
		GENITIVE = "узел улья ксеноморфов",
		DATIVE = "узел улья ксеноморфов",
		ACCUSATIVE = "узел улья ксеноморфов",
		INSTRUMENTAL = "узел улья ксеноморфов",
		PREPOSITIONAL = "узел улья ксеноорфов",
	)

/obj/item/organ/internal/xenos/hivenode/insert(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()
	M.faction |= "alien"
	M.add_language(LANGUAGE_XENOS)
	M.add_language(LANGUAGE_HIVE_XENOS)

/obj/item/organ/internal/xenos/hivenode/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	M.faction -= "alien"
	M.remove_language(LANGUAGE_XENOS)
	M.remove_language(LANGUAGE_HIVE_XENOS)
	. = ..()

/obj/item/organ/internal/xenos/neurotoxin
	name = "large xeno neurotoxin gland"
	desc = "Орган, ответственный за секрецию нейротоксина в организме ксеноморфа."
	gender = FEMALE
	icon_state = "neurotox"
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_NEUROTOXIN_GLAND
	origin_tech = "biotech=5;combat=5"
	alien_powers = list(/datum/action/cooldown/spell/pointed/projectile/neurotoxin_spit)

/obj/item/organ/internal/xenos/neurotoxin/get_ru_names()
	return alist(
		NOMINATIVE = "железа нейротоксина",
		GENITIVE = "железы нейротоксина",
		DATIVE = "железе нейротоксина",
		ACCUSATIVE = "железу нейротоксина",
		INSTRUMENTAL = "железой нейротоксина",
		PREPOSITIONAL = "железе нейротоксина",
	)

/obj/item/organ/internal/xenos/neurotoxin/sentinel
	name = "medium xeno neurotoxin gland"
	desc = "Орган, ответственный за секрецию нейротоксина в организме ксеноморфа. Эта принадлежала стражу"
	alien_powers = list(/datum/action/cooldown/spell/pointed/projectile/neurotoxin_spit/sentinel)

/obj/item/organ/internal/xenos/neurotoxin/sentinel/get_ru_names()
	return alist(
		NOMINATIVE = "железа нейротоксина стража",
		GENITIVE = "железы нейротоксина стража",
		DATIVE = "железе нейротоксина стража",
		ACCUSATIVE = "железу нейротоксина стража",
		INSTRUMENTAL = "железой нейротоксина стража",
		PREPOSITIONAL = "железе нейротоксина стража",
	)

/obj/item/organ/internal/xenos/resinspinner
	name = "xeno resin organ"//...there tiger....
	desc = "Орган, ответственный за секрецию смолы в организме ксеноморфа."
	gender = FEMALE
	icon_state = "liver-x"
	parent_organ_zone = BODY_ZONE_PRECISE_MOUTH
	slot = INTERNAL_ORGAN_RESIN_SPINNER
	origin_tech = "biotech=5;materials=4"
	alien_powers = list(/datum/action/cooldown/spell/build_resin)

/obj/item/organ/internal/xenos/resinspinner/get_ru_names()
	return alist(
		NOMINATIVE = "смоляная железа",
		GENITIVE = "смоляной железы",
		DATIVE = "смоляной железе",
		ACCUSATIVE = "смоляную железу",
		INSTRUMENTAL = "смоляной железой",
		PREPOSITIONAL = "смоляной железе",
	)

/obj/item/organ/internal/xenos/eggsac
	name = "xeno egg sac"
	desc = "Орган, ответственный за секрецию смолы в организме ксеноморфа."
	icon_state = "eggsac"
	parent_organ_zone = BODY_ZONE_PRECISE_GROIN
	slot = INTERNAL_ORGAN_EGGSAC
	w_class = WEIGHT_CLASS_BULKY
	origin_tech = "biotech=6"
	alien_powers = list(/datum/action/cooldown/spell/conjure/xeno_eggs)

/obj/item/organ/internal/xenos/eggsac/get_ru_names()
	return alist(
		NOMINATIVE = "яйцевой мешок ксеноморфов",
		GENITIVE = "яйцевого мешка ксеноморфов",
		DATIVE = "яйцевоу мешку ксеноморфов",
		ACCUSATIVE = "яйцевой мешок ксеноморфов",
		INSTRUMENTAL = "яйцевым мешком ксеноморфов",
		PREPOSITIONAL = "яйцевом мешке ксеноморфов",
	)
