/proc/meta_gas_list()
	var/list/gas_info = new (META_GAS_LENGTH)
	for(var/array_idx in 1 to length(gas_info))
		gas_info[array_idx] = list()
	var/list/gas_types = subtypesof(/datum/gas)
	ASSERT(GAS_TYPE_COUNT == length(gas_types),\
		"GAS_TYPE_COUNT != length(subtypesof(gas_types)), if you added new gas please increment GAS_TYPE_COUNT")
	for(var/datum/gas/gas_path as anything in gas_types)
		gas_info[META_GAS_SPECIFIC_HEAT][gas_path] = gas_path.specific_heat
		gas_info[META_GAS_NAME][gas_path] = gas_path.name
		gas_info[META_GAS_MOLES_VISIBLE][gas_path] = gas_path.moles_visible
		if(gas_info[META_GAS_MOLES_VISIBLE][gas_path])
			gas_info[META_GAS_OVERLAY][gas_path] += generate_gas_overlays(0, SSmapping.max_plane_offset, gas_path)
		gas_info[META_GAS_FUSION_POWER][gas_path] = gas_path.fusion_power
		gas_info[META_GAS_DANGER][gas_path] = gas_path.cargo_flags & GAS_DANGEROUS
		gas_info[META_GAS_ID][gas_path] = gas_path.id
		gas_info[META_GAS_DESC][gas_path] = gas_path.desc
		gas_info[META_GAS_PRIMARY_COLOR][gas_path] = gas_path.primary_color
		gas_info[META_BASE_VALUE][gas_path] = gas_path.base_value
		gas_info[META_GAS_MILLA_INDEX][gas_path] = gas_path.milla_index

	/datum/gas_mixture::gas_meta = gas_info // save the reference to the list
	return gas_info

/proc/generate_gas_overlays(old_offset, new_offset, datum/gas/gas_type)
	var/list/to_return = list()
	for(var/i in old_offset to new_offset)
		var/fill = list()
		to_return += list(fill)
		for(var/j in 1 to TOTAL_VISIBLE_STATES)
			var/obj/effect/overlay/gas/gas = new (gas_type.gas_overlay, log(4, (j + 0.4 * TOTAL_VISIBLE_STATES) / (0.35 * TOTAL_VISIBLE_STATES)) * 255, i)
			fill += gas
	return to_return

/proc/gas_id2path(id)
	var/list/meta_gas_id = GLOB.meta_gas_info[META_GAS_ID]
	if(id in meta_gas_id)
		return id
	for(var/path, meta_id in meta_gas_id)
		if(meta_id == id)
			return path
	return ""

GLOBAL_ALIST_INIT(gas_ru_names, alist(
	/datum/gas/oxygen = alist(
		NOMINATIVE = "кислород",
		GENITIVE = "кислорода",
		DATIVE = "кислороду",
		ACCUSATIVE = "кислород",
		INSTRUMENTAL = "кислородом",
		PREPOSITIONAL = "кислороде",
	),
	/datum/gas/nitrogen = alist(
		NOMINATIVE = "азот",
		GENITIVE = "азота",
		DATIVE = "азоту",
		ACCUSATIVE = "азот",
		INSTRUMENTAL = "азотом",
		PREPOSITIONAL = "азоте",
	),
	/datum/gas/carbon_dioxide = alist(
		NOMINATIVE = "углекислый газ",
		GENITIVE = "углекислого газа",
		DATIVE = "углекислому газу",
		ACCUSATIVE = "углекислый газ",
		INSTRUMENTAL = "углекислым газом",
		PREPOSITIONAL = "углекислом газе",
	),
	/datum/gas/plasma = alist(
		NOMINATIVE = "плазма",
		GENITIVE = "плазмы",
		DATIVE = "плазме",
		ACCUSATIVE = "плазму",
		INSTRUMENTAL = "плазмой",
		PREPOSITIONAL = "плазме",
	),
	/datum/gas/water_vapor = alist(
		NOMINATIVE = "водяной пар",
		GENITIVE = "водяного пара",
		DATIVE = "водяному пару",
		ACCUSATIVE = "водяной пар",
		INSTRUMENTAL = "водяным паром",
		PREPOSITIONAL = "водяном паре",
	),
	/datum/gas/hypernoblium = alist(
		NOMINATIVE = "гипер-ноблий",
		GENITIVE = "гипер-ноблия",
		DATIVE = "гипер-ноблию",
		ACCUSATIVE = "гипер-ноблий",
		INSTRUMENTAL = "гипер-ноблием",
		PREPOSITIONAL = "гипер-ноблии",
	),
	/datum/gas/nitrous_oxide = alist(
		NOMINATIVE = "закись азота",
		GENITIVE = "закиси азота",
		DATIVE = "закиси азота",
		ACCUSATIVE = "закись азота",
		INSTRUMENTAL = "закисью азота",
		PREPOSITIONAL = "закиси азота",
	),
	/datum/gas/nitrium = alist(
		NOMINATIVE = "нитрий",
		GENITIVE = "нитрия",
		DATIVE = "нитрию",
		ACCUSATIVE = "нитрий",
		INSTRUMENTAL = "нитрием",
		PREPOSITIONAL = "нитрии",
	),
	/datum/gas/tritium = alist(
		NOMINATIVE = "тритий",
		GENITIVE = "трития",
		DATIVE = "тритию",
		ACCUSATIVE = "тритий",
		INSTRUMENTAL = "тритием",
		PREPOSITIONAL = "тритии",
	),
	/datum/gas/bz = alist(
		NOMINATIVE = "БЗ",
		GENITIVE = "БЗ",
		DATIVE = "БЗ",
		ACCUSATIVE = "БЗ",
		INSTRUMENTAL = "БЗ",
		PREPOSITIONAL = "БЗ",
	),
	/datum/gas/pluoxium = alist(
		NOMINATIVE = "плюоксий",
		GENITIVE = "плюоксия",
		DATIVE = "плюоксию",
		ACCUSATIVE = "плюоксий",
		INSTRUMENTAL = "плюоксием",
		PREPOSITIONAL = "плюоксии",
	),
	/datum/gas/miasma = alist(
		NOMINATIVE = "миазма",
		GENITIVE = "миазмы",
		DATIVE = "миазме",
		ACCUSATIVE = "миазму",
		INSTRUMENTAL = "миазмой",
		PREPOSITIONAL = "миазме",
	),
	/datum/gas/freon = alist(
		NOMINATIVE = "фреон",
		GENITIVE = "фреона",
		DATIVE = "фреону",
		ACCUSATIVE = "фреон",
		INSTRUMENTAL = "фреоном",
		PREPOSITIONAL = "фреоне",
	),
	/datum/gas/hydrogen = alist(
		NOMINATIVE = "водород",
		GENITIVE = "водорода",
		DATIVE = "водороду",
		ACCUSATIVE = "водород",
		INSTRUMENTAL = "водородом",
		PREPOSITIONAL = "водороде",
	),
	/datum/gas/healium = alist(
		NOMINATIVE = "хилиум",
		GENITIVE = "хилиума",
		DATIVE = "хилиуму",
		ACCUSATIVE = "хилиум",
		INSTRUMENTAL = "хилиумом",
		PREPOSITIONAL = "хилиуме",
	),
	/datum/gas/proto_nitrate = alist(
		NOMINATIVE = "прото-нитрат",
		GENITIVE = "прото-нитрата",
		DATIVE = "прото-нитрату",
		ACCUSATIVE = "прото-нитрат",
		INSTRUMENTAL = "прото-нитратом",
		PREPOSITIONAL = "прото-нитрате",
	),
	/datum/gas/zauker = alist(
		NOMINATIVE = "заукер",
		GENITIVE = "заукера",
		DATIVE = "заукеру",
		ACCUSATIVE = "заукер",
		INSTRUMENTAL = "заукером",
		PREPOSITIONAL = "заукере",
	),
	/datum/gas/halon = alist(
		NOMINATIVE = "галон",
		GENITIVE = "галона",
		DATIVE = "галону",
		ACCUSATIVE = "галон",
		INSTRUMENTAL = "галоном",
		PREPOSITIONAL = "галоне",
	),
	/datum/gas/helium = alist(
		NOMINATIVE = "гелий",
		GENITIVE = "гелия",
		DATIVE = "гелию",
		ACCUSATIVE = "гелий",
		INSTRUMENTAL = "гелием",
		PREPOSITIONAL = "гелии",
	),
	/datum/gas/antinoblium = alist(
		NOMINATIVE = "антиноблий",
		GENITIVE = "антиноблия",
		DATIVE = "антиноблию",
		ACCUSATIVE = "антиноблий",
		INSTRUMENTAL = "антиноблием",
		PREPOSITIONAL = "антиноблии",
	),
	/datum/gas/agent_b = alist(
		NOMINATIVE = "агент b",
		GENITIVE = "агента b",
		DATIVE = "агенту b",
		ACCUSATIVE = "агент b",
		INSTRUMENTAL = "агентом b",
		PREPOSITIONAL = "агенте b",
	),
))

/*||||||||||||||/----------\||||||||||||||*\
||||||||||||||||[GAS DATUMS]||||||||||||||||
||||||||||||||||\__________/||||||||||||||||
|||| These should never be instantiated. ||||
|||| They exist only to make it easier   ||||
|||| to add a new gas. They are accessed ||||
|||| only by meta_gas_list().            ||||
\*||||||||||||||||||||||||||||||||||||||||*/

/datum/gas
	var/id = ""
	var/specific_heat = 0
	var/name = ""
	var/desc
	///icon_state in icons/effects/atmospherics.dmi
	var/gas_overlay = ""
	var/moles_visible = null
	///How much the gas accelerates a fusion reaction
	var/fusion_power = 0
	/// relative rarity compared to other gases, used when setting up the reactions list.
	var/rarity = 0
	/// Flags that relate to how the gas is handled in cargo
	/// GAS_PURCHASABLE - Can be purchased in cargo
	/// GAS_EXPORTABLE - Can be sold in cargo
	/// GAS_DANGEROUS - Is considered dangerous, requires elevated access to purchase
	var/cargo_flags = NONE
	/// How does a single mole of this gas buy/sell for?
	/// Formula to calculate maximum value is in [code\modules\cargo\exports\large_objects.dm].
	/// Only necessary for exportable or purchasable gases, otherwise meaningless.
	var/base_value = 0
	///RGB code for use when a generic color representing the gas is needed. Colors taken from contants.ts
	var/primary_color

	var/milla_index

/datum/gas/oxygen
	id = GAS_O2
	name = "Кислород"
	desc = "Газ, необходимый большинству форм жизни для выживания. Также является окислителем."
	specific_heat = 20
	primary_color = "#0000ff"
	base_value = 0.2
	milla_index = MILLA_INDEX_OXYGEN

/datum/gas/nitrogen
	id = GAS_N2
	name = "Азот"
	desc = "Очень распространённый газ, который используется для заполнения искусственных атмосфер до пригодного для жизни давления."
	specific_heat = 20
	rarity = 1000
	cargo_flags = GAS_PURCHASABLE
	base_value = 0.1
	primary_color = "#ffff00"
	milla_index = MILLA_INDEX_NITROGEN

/datum/gas/carbon_dioxide
	id = GAS_CO2
	name = "Углекислый газ"
	desc = "Продукт жизнедеятельности при дыхании, также образуется при горении."
	specific_heat = 30
	rarity = 700
	cargo_flags = GAS_PURCHASABLE|GAS_DANGEROUS
	base_value = 0.2
	primary_color = COLOR_GRAY
	milla_index = MILLA_INDEX_CARBON_DIOXIDE

/datum/gas/plasma
	id = GAS_PLASMA
	name = "Плазма"
	desc = "Горючий газ с множеством других любопытных свойств. Его исследование — одна из главных целей NT."
	specific_heat = 200
	gas_overlay = "plasma"
	moles_visible = MOLES_GAS_VISIBLE
	cargo_flags = GAS_DANGEROUS
	rarity = 800
	base_value = 1.5
	primary_color = "#ffc0cb"
	milla_index = MILLA_INDEX_PLASMA

/datum/gas/water_vapor
	id = GAS_WATER_VAPOR
	name = "Водяной пар"
	desc = "Вода в газообразной форме. Делает полы скользкими и обмывает предметы на них."
	specific_heat = 33
	gas_overlay = "water_vapor"
	moles_visible = MOLES_GAS_VISIBLE * 8
	fusion_power = 8
	rarity = 500
	cargo_flags = GAS_PURCHASABLE
	base_value = 0.5
	primary_color = "#b0c4de"
	milla_index = MILLA_INDEX_WATER_VAPOR

/datum/gas/hypernoblium
	id = GAS_HYPER_NOBLIUM
	name = "Гипер-ноблий"
	desc = "Самый благородный из всех газов. Высокие концентрации гипер-ноблия активно препятствуют протеканию реакций."
	specific_heat = 2000
	gas_overlay = "freon"
	moles_visible = MOLES_GAS_VISIBLE
	fusion_power = 10
	rarity = 50
	cargo_flags = GAS_EXPORTABLE
	base_value = 2.5
	primary_color = COLOR_TEAL
	milla_index = MILLA_INDEX_HYPER_NOBLIUM

/datum/gas/nitrous_oxide
	id = GAS_N2O
	name = "Закись азота"
	desc = "Вызывает сонливость, эйфорию и в конечном итоге потерю сознания. Обычно используется как анестетик при хирургических процедурах и иногда как рекреационный наркотик"
	specific_heat = 40
	gas_overlay = "nitrous_oxide"
	moles_visible = MOLES_GAS_VISIBLE * 4
	fusion_power = 10
	rarity = 600
	cargo_flags = GAS_PURCHASABLE|GAS_DANGEROUS
	base_value = 1.5
	primary_color = "#ffe4c4"
	milla_index = MILLA_INDEX_NITROUS_OXIDE

/datum/gas/nitrium
	id = GAS_NITRIUM
	name = "Нитрий"
	desc = "Экспериментальный (и слегка токсичный) газ, повышающий работоспособность: при вдыхании увеличивает скорость и внимательность."
	specific_heat = 10
	fusion_power = 7
	gas_overlay = "nitrium"
	moles_visible = MOLES_GAS_VISIBLE
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	rarity = 1
	base_value = 6
	primary_color = "#a52a2a"
	milla_index = MILLA_INDEX_NITRIUM

/datum/gas/tritium
	id = GAS_TRITIUM
	name = "Тритий"
	desc = "Легковоспламеняющийся и радиоактивный газ."
	specific_heat = 10
	gas_overlay = "tritium"
	moles_visible = MOLES_GAS_VISIBLE
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	fusion_power = 5
	rarity = 300
	base_value = 2.5
	primary_color = "#32cd32"
	milla_index = MILLA_INDEX_TRITIUM

/datum/gas/bz
	id = GAS_BZ
	name = "БЗ"
	desc = "Мощное галлюциногенное нервно-паралитическое вещество, способное вызывать когнитивные повреждения."
	specific_heat = 20
	fusion_power = 8
	rarity = 400
	cargo_flags = GAS_PURCHASABLE|GAS_EXPORTABLE|GAS_DANGEROUS
	base_value = 1.5
	primary_color = "#9370db"
	milla_index = MILLA_INDEX_BZ

/datum/gas/pluoxium
	id = GAS_PLUOXIUM
	name = "Плюоксий"
	desc = "Альтернатива кислороду, в восемь раз более эффективная при диффузии в лёгких и даже обладающая слабыми целебными свойствами — при этом сам не является окислителем."
	specific_heat = 80
	fusion_power = -10
	rarity = 200
	cargo_flags = GAS_EXPORTABLE
	base_value = 2.5
	primary_color = "#7b68ee"
	milla_index = MILLA_INDEX_PLUOXIUM

/datum/gas/miasma
	id = GAS_MIASMA
	name = "Миазма"
	desc = "Миазма — не обязательно газ, а скорее биологические загрязнители, присутствующие в атмосфере и известные тем, что вызывают болезни и тошноту."
	specific_heat = 20
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "miasma"
	moles_visible = MOLES_GAS_VISIBLE * 60
	rarity = 250
	base_value = 1
	primary_color = COLOR_OLIVE
	milla_index = MILLA_INDEX_MIASMA

/datum/gas/freon
	id = GAS_FREON
	name = "Фреон"
	desc = "Хладагент. В основном используется благодаря своей эндотермической реакции с кислородом."
	specific_heat = 600
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "freon"
	moles_visible = MOLES_GAS_VISIBLE *30
	fusion_power = -5
	rarity = 10
	base_value = 5
	primary_color = "#afeeee"
	milla_index = MILLA_INDEX_FREON

/datum/gas/hydrogen
	id = GAS_HYDROGEN
	name = "Водород"
	desc = "Легковоспламеняющийся газ."
	specific_heat = 15
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	fusion_power = 2
	rarity = 600
	base_value = 1
	primary_color = "#ffffff"
	milla_index = MILLA_INDEX_HYDROGEN

/datum/gas/healium
	id = GAS_HEALIUM
	name = "Хилиум"
	desc = "Экспериментальная альтернатива анестетику, вызывающая состояние бессознательности и при вдыхании ускоряющая заживление и регенерацию."
	specific_heat = 10
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "healium"
	moles_visible = MOLES_GAS_VISIBLE
	rarity = 300
	base_value = 5.5
	primary_color = "#fa8072"
	milla_index = MILLA_INDEX_HEALIUM

/datum/gas/proto_nitrate
	id = GAS_PROTO_NITRATE
	name = "Прото-нитрат"
	desc = "Нестабильный газ, вступающий в совершенно разные реакции с другими газами."
	specific_heat = 30
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "proto_nitrate"
	moles_visible = MOLES_GAS_VISIBLE
	rarity = 200
	base_value = 2.5
	primary_color = "#adff2f"
	milla_index = MILLA_INDEX_PROTO_NITRATE

/datum/gas/zauker
	id = GAS_ZAUKER
	name = "Заукер"
	desc = "Высокотоксичный и сложный в производстве газ. Разлагается при контакте с азотом, что делает его относительно безопасным в атмосферах, подобных земной."
	specific_heat = 350
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "zauker"
	moles_visible = MOLES_GAS_VISIBLE
	rarity = 1
	base_value = 7
	primary_color = "#006400"
	milla_index = MILLA_INDEX_ZAUKER

/datum/gas/halon
	id = GAS_HALON
	name = "Галон"
	desc = "Мощное средство для подавления огня. Удаляет кислород из высокотемпературных пожаров и охлаждает область."
	specific_heat = 175
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "halon"
	moles_visible = MOLES_GAS_VISIBLE
	rarity = 300
	base_value = 4
	milla_index = MILLA_INDEX_HALON

/datum/gas/helium
	id = GAS_HELIUM
	name = "Гелий"
	desc = "Инертный благородный газ, образующийся при синтезе водорода и его производных. Известен тем, что легче воздуха, и способностью повышать тембр голоса при вдыхании."
	specific_heat = 15
	fusion_power = 7
	rarity = 50
	cargo_flags = GAS_EXPORTABLE
	base_value = 3.5
	primary_color = "#f0f8ff"
	milla_index = MILLA_INDEX_HELIUM

/datum/gas/antinoblium
	id = GAS_ANTINOBLIUM
	name = "Антиноблий"
	desc = "Таинственный и высокореактивный газ, известный способностью воспроизводить себя. Высоко ценится из-за своей редкости и экспортируется по высокой цене."
	specific_heat = 1
	cargo_flags = GAS_DANGEROUS|GAS_EXPORTABLE
	gas_overlay = "antinoblium"
	moles_visible = MOLES_GAS_VISIBLE
	fusion_power = 20
	rarity = 1
	base_value = 10
	milla_index = MILLA_INDEX_ANTINOBLIUM

/datum/gas/agent_b
	id = GAS_AGENT_B
	name = "Агент b"
	desc = "Неизвестный газ."
	specific_heat = 300
	rarity = 300
	primary_color = COLOR_GRAY
	base_value = 5
	milla_index = MILLA_INDEX_AGENT_B

/obj/effect/overlay/gas
	icon = 'icons/effects/atmospherics.dmi'
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE  // should only appear in vis_contents, but to be safe
	layer = FLY_LAYER
	plane = ABOVE_GAME_PLANE
	appearance_flags = TILE_BOUND
	vis_flags = NONE
	// The visual offset we are "on".
	// Can't use the traditional loc because we are stored in nullspace, and we can't set plane before init because of the helping that SET_PLANE_EXPLICIT does IN init
	var/plane_offset = 0

/obj/effect/overlay/gas/New(state, alph, offset)
	. = ..()
	icon_state = state
	alpha = alph
	plane_offset = offset

/obj/effect/overlay/gas/Initialize(mapload)
	. = ..()
	SET_PLANE_W_SCALAR(src, initial(plane), plane_offset)
