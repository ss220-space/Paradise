/datum/gas_reaction/standard/water_vapor/init_factors()
	factor = list(
		/datum/gas/water_vapor = "Конденсация потребляет моли в зависимости от насыщенности паром.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Замерзает тайл при [WATER_VAPOR_DEPOSITION_POINT]K или ниже, \
			увлажняет его при [WATER_VAPOR_CONDENSATION_POINT]K или ниже.",
		GAS_REACTION_FACTOR_HOT_LOCATION = "Может происходить только на тайлах.",
	)

/datum/gas_reaction/standard/miaster/init_factors()
	factor = list(
		/datum/gas/miasma = "[capitalize(GLOB.gas_ru_names[/datum/gas/miasma][NOMINATIVE])] стерилизуется со скоростью, масштабирующейся \
			от разницы между температурой и [MIASTER_STERILIZATION_TEMP]K.",
		/datum/gas/oxygen = "Один моль [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] выделяется на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/miasma][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Более высокая температура увеличивает скорость стерилизации [GLOB.gas_ru_names[/datum/gas/miasma][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[MIASTER_STERILIZATION_ENERGY] джоулей энергии выделяется на каждый моль стерилизованного [GLOB.gas_ru_names[/datum/gas/miasma][GENITIVE]].",
	)

/datum/gas_reaction/standard/plasmafire/init_factors()
	factor = list(
		/datum/gas/oxygen = "Потребление [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] определяется температурой, \
			варьируясь от [OXYGEN_BURN_RATIO_BASE] молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]] при [PLASMA_MINIMUM_BURN_TEMPERATURE]K \
			до [OXYGEN_BURN_RATIO_BASE - 1] молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]] при [PLASMA_MINIMUM_BURN_TEMPERATURE]K \
			при перенасыщении смеси. В остальных случаях потребляется [PLASMA_BURN_OXYGEN_PER_PLASMA] молей [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] \
			на моль [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]].",
		/datum/gas/plasma = "[capitalize(GLOB.gas_ru_names[/datum/gas/plasma][NOMINATIVE])] потребляется со скоростью, линейно масштабирующейся \
			от нуля при [PLASMA_MINIMUM_BURN_TEMPERATURE]K до полной при [PLASMA_MINIMUM_BURN_TEMPERATURE]K.",
		/datum/gas/tritium = "[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] образуется в количестве 1 моль на моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]], \
			если [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] присутствует как минимум в [SUPER_SATURATION_THRESHOLD] раз больше, чем [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]].",
		/datum/gas/water_vapor = "[capitalize(GLOB.gas_ru_names[/datum/gas/water_vapor][NOMINATIVE])] образуется в количестве 0,25 молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]], \
			если [GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE]] не образуется.",
		/datum/gas/carbon_dioxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/carbon_dioxide][NOMINATIVE])] образуется в количестве 0,75 молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]], \
			если [GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE]] не образуется.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Минимальная температура [PLASMA_MINIMUM_BURN_TEMPERATURE]K для протекания. \
			Более высокая температура вплоть до [PLASMA_BURN_OPTIMAL_TEMPERATURE]K увеличивает скорость потребления [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[FIRE_PLASMA_ENERGY_RELEASED] джоулей энергии выделяется на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]].",
	)

/datum/gas_reaction/standard/h2fire/init_factors()
	factor = list(
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] потребляется в количестве [HYDROGEN_BURN_OXYGEN_PER_HYDROGEN] молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/hydrogen][GENITIVE]].",
		/datum/gas/hydrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] потребляется со скоростью, масштабирующейся с температурой, \
			от [HYDROGEN_MINIMUM_BURN_TEMPERATURE]K (половинная скорость) до [HYDROGEN_OPTIMAL_BURN_TEMPERATURE]K (полная скорость).",
		/datum/gas/water_vapor = "[capitalize(GLOB.gas_ru_names[/datum/gas/water_vapor][NOMINATIVE])] производится в количестве 1 моль на моль сожжённого [GLOB.gas_ru_names[/datum/gas/hydrogen][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Минимальная температура [HYDROGEN_MINIMUM_BURN_TEMPERATURE]K для протекания. \
			Скорость потребления линейно масштабируется от половины при [HYDROGEN_MINIMUM_BURN_TEMPERATURE]K до полной при [HYDROGEN_OPTIMAL_BURN_TEMPERATURE]K.",
		GAS_REACTION_FACTOR_ENERGY = "[FIRE_HYDROGEN_ENERGY_RELEASED] джоулей энергии выделяется на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/hydrogen][GENITIVE]].",
	)

/datum/gas_reaction/standard/tritfire/init_factors()
	factor = list(
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] потребляется в количестве 0,5 молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]]. \
			Более высокая концентрация [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] вплоть до [TRITIUM_OXYGEN_FULLBURN] раз \
			относительно [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]] увеличивает скорость потребления [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]].",
		/datum/gas/tritium = "[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] потребляется очень быстро, пока хватает [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] для поддержания горения.",
		/datum/gas/water_vapor = "[capitalize(GLOB.gas_ru_names[/datum/gas/water_vapor][NOMINATIVE])] производится в количестве 1 моль на моль сожжённого [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Минимальная температура [FIRE_MINIMUM_TEMPERATURE_TO_EXIST]K для протекания",
		GAS_REACTION_FACTOR_ENERGY = "[FIRE_TRITIUM_ENERGY_RELEASED] джоулей энергии выделяется на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]].",
		GAS_REACTION_FACTOR_RADIATION = "Эта реакция излучает радиацию, пропорциональную выделенной энергии.",
	)

/datum/gas_reaction/standard/freonfire/init_factors()
	factor = list(
		/datum/gas/oxygen = "Потребление [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] определяется температурой, \
			варьируясь от [OXYGEN_BURN_RATIO_BASE] молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]] при [FREON_LOWER_TEMPERATURE]K \
			до [OXYGEN_BURN_RATIO_BASE - 1] молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]] при [FREON_MAXIMUM_BURN_TEMPERATURE]K. \
			Более высокая концентрация [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] вплоть до [FREON_OXYGEN_FULLBURN] раз \
			относительно [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]] увеличивает скорость потребления [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		/datum/gas/freon = "[capitalize(GLOB.gas_ru_names[/datum/gas/freon][NOMINATIVE])] потребляется со скоростью, масштабирующейся с расстоянием температуры \
			от [FREON_MAXIMUM_BURN_TEMPERATURE]K. Его соотношение с [GLOB.gas_ru_names[/datum/gas/oxygen][INSTRUMENTAL]] также определяет скорость потребления.",
		/datum/gas/carbon_dioxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/carbon_dioxide][NOMINATIVE])] образуется в количестве 1 моль на моль потреблённого [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [FREON_LOWER_TEMPERATURE] - [FREON_MAXIMUM_BURN_TEMPERATURE]K.",
		GAS_REACTION_FACTOR_ENERGY = "[FIRE_FREON_ENERGY_CONSUMED] джоулей энергии поглощается на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		GAS_REACTION_FACTOR_HOT_ICE = "Эта реакция производит «горячий лёд» при протекании между [HOT_ICE_FORMATION_MINIMUM_TEMPERATURE]-[HOT_ICE_FORMATION_MAXIMUM_TEMPERATURE]K.",
	)

/datum/gas_reaction/standard/nitrousformation/init_factors()
	factor = list(
		/datum/gas/oxygen = "Для протекания реакции необходимо присутствие 10 молей [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] потребляется в количестве 0,5 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
		/datum/gas/nitrogen = "Для протекания реакции необходимо присутствие 20 молей [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] потребляется в количестве 1 моль на моль образованного [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
		/datum/gas/bz = "Для протекания реакции необходимо присутствие 5 молей [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]]. Не потребляется.",
		/datum/gas/nitrous_oxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrous_oxide][NOMINATIVE])] производится быстро.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [N2O_FORMATION_MIN_TEMPERATURE] - [N2O_FORMATION_MAX_TEMPERATURE]K",
		GAS_REACTION_FACTOR_ENERGY = "[N2O_FORMATION_ENERGY] джоулей энергии выделяется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
	)

/datum/gas_reaction/standard/nitrous_decomp/init_factors()
	factor = list(
		/datum/gas/nitrous_oxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrous_oxide][NOMINATIVE])] разлагается со скоростью \
			0,00002 * (T - 0,00001 * T^2) за тик, ограниченной \[0, 1\].",
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] образуется в количестве 0,5 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
		/datum/gas/nitrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] образуется в количестве 1 моль на моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только выше [N2O_DECOMPOSITION_MIN_TEMPERATURE]K.",
		GAS_REACTION_FACTOR_ENERGY = "[N2O_DECOMPOSITION_ENERGY] джоулей энергии выделяется на каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]].",
	)

/datum/gas_reaction/standard/bzformation/init_factors()
	factor = list(
		/datum/gas/plasma = "Каждый моль образованного [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]] потребляет 0,8 молей [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]]. \
			Если [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]] больше, чем [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]], скорость образования [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]] замедляется.",
		/datum/gas/nitrous_oxide = "Каждый моль образованного [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]] потребляет 0,4 молей [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]]. \
			Если [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] меньше, чем [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]], скорость реакции замедляется. \
			При трёхкратном количестве [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]] относительно [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] \
			он начинает разлагаться на [GLOB.gas_ru_names[/datum/gas/nitrogen][ACCUSATIVE]] и [GLOB.gas_ru_names[/datum/gas/oxygen][ACCUSATIVE]] — \
			чем ниже соотношение, тем больше [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] разлагается.",
		/datum/gas/bz = "Чем ниже давление и больше объём, тем больше образуется [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]]. \
			Меньшее количество [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]], чем [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]], замедляет реакцию.",
		/datum/gas/nitrogen = "Каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] даёт 1 моль [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]]. \
			Более низкое соотношение [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] к [GLOB.gas_ru_names[/datum/gas/plasma][DATIVE]] означает более высокое соотношение разложения к производству [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		/datum/gas/oxygen = "Каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] даёт 0,5 молей [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]]. \
			Более низкое соотношение [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] к [GLOB.gas_ru_names[/datum/gas/plasma][DATIVE]] означает более высокое соотношение разложения к производству [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[BZ_FORMATION_ENERGY] джоулей энергии выделяется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]]. \
			Разложение [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][GENITIVE]] выделяет [N2O_DECOMPOSITION_ENERGY] на моль разложившегося.",
	)

/datum/gas_reaction/standard/pluox_formation/init_factors()
	factor = list(
		/datum/gas/carbon_dioxide = "1 моль [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][GENITIVE]] потребляется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/pluoxium][GENITIVE]].",
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] потребляется в количестве 0,5 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/pluoxium][GENITIVE]].",
		/datum/gas/tritium = "[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] преобразуется в [GLOB.gas_ru_names[/datum/gas/hydrogen][ACCUSATIVE]] в количестве 0,01 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/pluoxium][GENITIVE]].",
		/datum/gas/pluoxium = "[capitalize(GLOB.gas_ru_names[/datum/gas/pluoxium][NOMINATIVE])] производится с постоянной скоростью в любой данной смеси.",
		/datum/gas/hydrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] образуется из [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]], теряющего свои нейтроны.",
		GAS_REACTION_FACTOR_ENERGY = "[PLUOXIUM_FORMATION_ENERGY] джоулей энергии выделяется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/pluoxium][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [PLUOXIUM_FORMATION_MIN_TEMP] - [PLUOXIUM_FORMATION_MAX_TEMP]K",
	)

/datum/gas_reaction/standard/nitrium_formation/init_factors()
	factor = list(
		/datum/gas/bz = "Для протекания реакции необходимо присутствие 5 молей [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/bz][NOMINATIVE])] потребляется в количестве 0,05 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		/datum/gas/tritium = "Для протекания реакции необходимо присутствие 20 молей [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] потребляется в количестве 1 моль на моль образованного [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		/datum/gas/nitrogen = "Для протекания реакции необходимо присутствие 10 молей [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] потребляется в количестве 1 моль на моль образованного [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		/datum/gas/nitrium = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrium][NOMINATIVE])] производится со скоростью, масштабирующейся с температурой.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только выше [NITRIUM_FORMATION_MIN_TEMP]K",
		GAS_REACTION_FACTOR_ENERGY = "[NITRIUM_FORMATION_ENERGY] джоулей энергии поглощается на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
	)

/datum/gas_reaction/standard/nitrium_decomposition/init_factors()
	factor = list(
		/datum/gas/oxygen = "Для протекания реакции необходимо присутствие [MINIMUM_MOLE_COUNT] молей [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]]. Не потребляется.",
		/datum/gas/nitrium = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrium][NOMINATIVE])] потребляется со скоростью, масштабирующейся с температурой.",
		/datum/gas/hydrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] производится в количестве 1 моль на моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		/datum/gas/nitrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] производится в количестве 1 моль на моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только ниже [NITRIUM_DECOMPOSITION_MAX_TEMP]. Более высокая температура увеличивает скорость разложения [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[NITRIUM_DECOMPOSITION_ENERGY] джоулей энергии выделяется на каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/nitrium][GENITIVE]].",
	)

/datum/gas_reaction/standard/freonformation/init_factors()
	factor = list(
		/datum/gas/plasma = "Необходимо присутствие как минимум 0,06 молей [GLOB.gas_ru_names[/datum/gas/plasma][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/plasma][NOMINATIVE])] потребляется в количестве 0,6 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		/datum/gas/carbon_dioxide = "Необходимо присутствие как минимум 0,03 молей [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/carbon_dioxide][NOMINATIVE])] потребляется в количестве 0,3 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		/datum/gas/bz = "Необходимо присутствие как минимум 0,01 молей [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/bz][NOMINATIVE])] потребляется в количестве 0,1 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]].",
		/datum/gas/freon = "[capitalize(GLOB.gas_ru_names[/datum/gas/freon][NOMINATIVE])] производится со скоростью, масштабирующейся с температурой. \
			См. фактор температуры для подробностей.",
		GAS_REACTION_FACTOR_ENERGY = "От 100 до 800 джоулей энергии поглощается на каждый моль произведённого [GLOB.gas_ru_names[/datum/gas/freon][GENITIVE]]", // Я не знаю, почему выделение энергии тоже является сигмоидальной функцией, но, честно говоря, оно должно быть просто постоянным.
		GAS_REACTION_FACTOR_TEMPERATURE = "Минимальная температура [FIRE_MINIMUM_TEMPERATURE_TO_EXIST + 100]K для протекания. \
			Скорость производства достигает пика при 800K — однако при температурах выше 5500K \
			скорость производства может превысить низкотемпературный пик (достигая трёхкратного ускорения при 8500K).",
	)

/datum/gas_reaction/standard/nobliumformation/init_factors()
	factor = list(
		/datum/gas/nitrogen = "Для протекания реакции необходимо присутствие 10 молей [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] потребляется в количестве 10 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/hypernoblium][GENITIVE]].",
		/datum/gas/tritium = "Для протекания реакции необходимо присутствие 5 молей [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] потребляется в количестве 5 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/hypernoblium][GENITIVE]]. \
				Относительная скорость потребления [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]] снижается при воздействии [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		/datum/gas/hypernoblium = "Производство [GLOB.gas_ru_names[/datum/gas/hypernoblium][GENITIVE]] масштабируется на основе суммы \
			молей [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]] и [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[NOBLIUM_FORMATION_ENERGY] джоулей энергии выделяется на каждый моль произведённого [GLOB.gas_ru_names[/datum/gas/hypernoblium][GENITIVE]].",
		/datum/gas/bz = "[capitalize(GLOB.gas_ru_names[/datum/gas/bz][NOMINATIVE])] не потребляется в реакции, но снижает количество выделяемой энергии. \
			Он также снижает количество потребляемого [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]] на соотношение \
			между [GLOB.gas_ru_names[/datum/gas/tritium][INSTRUMENTAL]] и [GLOB.gas_ru_names[/datum/gas/bz][INSTRUMENTAL]]; большее количество [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]], чем [GLOB.gas_ru_names[/datum/gas/tritium][GENITIVE]], снизит его сильнее.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [NOBLIUM_FORMATION_MIN_TEMP] - [NOBLIUM_FORMATION_MAX_TEMP]K",
	)

/datum/gas_reaction/standard/halon_o2removal/init_factors()
	factor = list(
		/datum/gas/halon = "[capitalize(GLOB.gas_ru_names[/datum/gas/halon][NOMINATIVE])] потребляется со скоростью, масштабирующейся с температурой.",
		/datum/gas/oxygen = "20 молей [GLOB.gas_ru_names[/datum/gas/oxygen][GENITIVE]] потребляется на моль сожжённого [GLOB.gas_ru_names[/datum/gas/halon][GENITIVE]].",
		/datum/gas/carbon_dioxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/carbon_dioxide][NOMINATIVE])] производится в количестве 5 молей на моль потреблённого [GLOB.gas_ru_names[/datum/gas/halon][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[HALON_COMBUSTION_ENERGY] джоулей энергии поглощается на каждый моль потреблённого [GLOB.gas_ru_names[/datum/gas/halon][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только выше [FIRE_MINIMUM_TEMPERATURE_TO_EXIST]K. Более высокая температура увеличивает скорость потребления [GLOB.gas_ru_names[/datum/gas/halon][GENITIVE]].",
	)

/datum/gas_reaction/standard/healium_formation/init_factors()
	factor = list(
		/datum/gas/bz = "[capitalize(GLOB.gas_ru_names[/datum/gas/bz][NOMINATIVE])] потребляется в количестве 1/12 моля на моль образованного [GLOB.gas_ru_names[/datum/gas/healium][GENITIVE]].",
		/datum/gas/freon = "[capitalize(GLOB.gas_ru_names[/datum/gas/freon][NOMINATIVE])] потребляется в количестве 11/12 моля на моль образованного [GLOB.gas_ru_names[/datum/gas/healium][GENITIVE]].",
		/datum/gas/healium = "[capitalize(GLOB.gas_ru_names[/datum/gas/healium][NOMINATIVE])] образуется со скоростью, масштабирующейся с температурой.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [HEALIUM_FORMATION_MIN_TEMP] - [HEALIUM_FORMATION_MAX_TEMP]. \
			Более высокая температура увеличивает скорость образования [GLOB.gas_ru_names[/datum/gas/healium][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[HEALIUM_FORMATION_ENERGY/3] джоулей энергии выделяется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/healium][GENITIVE]].",
	)

/datum/gas_reaction/standard/zauker_formation/init_factors()
	factor = list(
		/datum/gas/hypernoblium = "[capitalize(GLOB.gas_ru_names[/datum/gas/hypernoblium][NOMINATIVE])] потребляется в количестве 0,02 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
		/datum/gas/nitrium = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrium][NOMINATIVE])] потребляется в количестве 1 моль на моль образованного [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
		/datum/gas/zauker = "[capitalize(GLOB.gas_ru_names[/datum/gas/zauker][NOMINATIVE])] производится со скоростью, масштабирующейся с температурой.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [ZAUKER_FORMATION_MIN_TEMPERATURE] - [ZAUKER_FORMATION_MAX_TEMPERATURE]K. Скорость образования [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]] пропорциональна температуре.",
		GAS_REACTION_FACTOR_ENERGY = "[2 * ZAUKER_FORMATION_ENERGY] джоулей энергии поглощается на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
	)

/datum/gas_reaction/standard/zauker_decomp/init_factors() //Фиксированная скорость реакции
	factor = list(
		/datum/gas/zauker = "[capitalize(GLOB.gas_ru_names[/datum/gas/zauker][NOMINATIVE])] потребляется в количестве [ZAUKER_DECOMPOSITION_MAX_RATE SECONDS / SSair.wait] молей в секунду в любой уникальной газовой смеси.",
		/datum/gas/nitrogen = "Для протекания этой реакции необходимо присутствие как минимум [MINIMUM_MOLE_COUNT] молей [GLOB.gas_ru_names[/datum/gas/nitrogen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] производится в количестве 0,7 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] производится в количестве 0,3 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[ZAUKER_DECOMPOSITION_ENERGY] джоулей энергии выделяется на каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/zauker][GENITIVE]].",
	)

/datum/gas_reaction/standard/proto_nitrate_formation/init_factors()
	factor = list(
		/datum/gas/pluoxium = "[capitalize(GLOB.gas_ru_names[/datum/gas/pluoxium][NOMINATIVE])] потребляется в количестве 1/11 моля на моль образованного [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
		/datum/gas/hydrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] потребляется в количестве 10/11 моля на моль образованного [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
		/datum/gas/proto_nitrate = "[capitalize(GLOB.gas_ru_names[/datum/gas/proto_nitrate][NOMINATIVE])] производится со скоростью, масштабирующейся с температурой.",
		GAS_REACTION_FACTOR_ENERGY = "[PN_FORMATION_ENERGY / 2.2] джоулей энергии выделяется на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [PN_FORMATION_MIN_TEMPERATURE] - [PN_FORMATION_MAX_TEMPERATURE]K. \
			Более высокая температура увеличивает скорость образования [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
	)

/datum/gas_reaction/standard/proto_nitrate_hydrogen_response/init_factors() // Фиксированная скорость реакции
	factor = list(
		/datum/gas/hydrogen = "Для протекания реакции необходимо присутствие [PN_HYDROGEN_CONVERSION_THRESHOLD] молей [GLOB.gas_ru_names[/datum/gas/hydrogen][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] потребляется в количестве 2 молей на моль образованного [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
		/datum/gas/proto_nitrate = "Для протекания реакции необходимо присутствие [MINIMUM_MOLE_COUNT] молей [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/proto_nitrate][NOMINATIVE])] производится со скоростью, масштабирующейся с его количеством молей, \
			до максимума [PN_HYDROGEN_CONVERSION_MAX_RATE * 0.5 SECONDS / SSair.wait] молей в секунду.",
		GAS_REACTION_FACTOR_ENERGY = "[PN_HYDROGEN_CONVERSION_ENERGY * 2] джоулей энергии поглощается на каждый моль образованного [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
	)

/datum/gas_reaction/standard/proto_nitrate_tritium_response/init_factors()
	factor = list(
		/datum/gas/tritium = "[capitalize(GLOB.gas_ru_names[/datum/gas/tritium][NOMINATIVE])] излучает свои нейтроны со скоростью, масштабирующейся с температурой и количеством молей [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]].",
		/datum/gas/proto_nitrate = "[capitalize(GLOB.gas_ru_names[/datum/gas/proto_nitrate][NOMINATIVE])] потребляется в количестве 0,005 молей на моль высвобожденных нейтронов.",
		/datum/gas/hydrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/hydrogen][NOMINATIVE])] остаётся после того, как нейтроны вылетают.",
		GAS_REACTION_FACTOR_ENERGY = "[PN_TRITIUM_CONVERSION_ENERGY / 2] джоулей энергии выделяется на каждый моль высвобожденного нейтрона.",
		GAS_REACTION_FACTOR_RADIATION = "Нейтроны высвобождаются в виде ионизирующего излучения.",
	)

/datum/gas_reaction/standard/proto_nitrate_bz_response/init_factors()
	factor = list(
		/datum/gas/proto_nitrate = "Для протекания реакции необходимо присутствие [MINIMUM_MOLE_COUNT] молей [GLOB.gas_ru_names[/datum/gas/proto_nitrate][GENITIVE]]. \
			[capitalize(GLOB.gas_ru_names[/datum/gas/proto_nitrate][NOMINATIVE])] ускоряет разложение [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		/datum/gas/bz = "[capitalize(GLOB.gas_ru_names[/datum/gas/bz][NOMINATIVE])] разлагается на [GLOB.gas_ru_names[/datum/gas/plasma][ACCUSATIVE]] и [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][ACCUSATIVE]]. \
			Затем [GLOB.gas_ru_names[/datum/gas/nitrous_oxide][NOMINATIVE]] разлагается на [GLOB.gas_ru_names[/datum/gas/nitrogen][ACCUSATIVE]] и [GLOB.gas_ru_names[/datum/gas/oxygen][ACCUSATIVE]], \
			а [GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE]] затем распадается на [GLOB.gas_ru_names[/datum/gas/helium][ACCUSATIVE]].",
		/datum/gas/nitrogen = "[capitalize(GLOB.gas_ru_names[/datum/gas/nitrogen][NOMINATIVE])] производится в количестве 0,4 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		/datum/gas/helium = "[capitalize(GLOB.gas_ru_names[/datum/gas/helium][NOMINATIVE])] производится в количестве 1,6 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		/datum/gas/plasma = "[capitalize(GLOB.gas_ru_names[/datum/gas/plasma][NOMINATIVE])] производится в количестве 0,8 молей на моль разложившегося [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		GAS_REACTION_FACTOR_ENERGY = "[PN_BZASE_ENERGY] джоулей энергии выделяется на каждый моль разложившегося [GLOB.gas_ru_names[/datum/gas/bz][GENITIVE]].",
		GAS_REACTION_FACTOR_RADIATION = "Во время этого процесса разложения выделяется радиация.",
		"Hallucinations" = "Эта реакция может вызывать галлюцинации у различных углеродных форм жизни поблизости.",
		"Nuclear Particles" = "Эта реакция испускает чрезвычайно высокоэнергетические ядерные частицы, \
			до [2 * PN_BZASE_NUCLEAR_PARTICLE_MAXIMUM] в секунду на каждую уникальную газовую смесь.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только между [PN_BZASE_MIN_TEMP] - [PN_BZASE_MAX_TEMP]K.",
	)

/datum/gas_reaction/standard/antinoblium_replication/init_factors()
	factor = list(
		/datum/gas/antinoblium = "Для самовоспроизведения необходимо [MOLES_GAS_VISIBLE] молей [GLOB.gas_ru_names[/datum/gas/antinoblium][GENITIVE]]. \
			Требуется преобразование других газов в [GLOB.gas_ru_names[/datum/gas/antinoblium][ACCUSATIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только выше [REACTION_OPPRESSION_MIN_TEMP]K."
	)

/datum/gas_reaction/standard/agent_b_conversion/init_factors()
	factor = list(
		/datum/gas/agent_b = "[capitalize(GLOB.gas_ru_names[/datum/gas/agent_b][NOMINATIVE])] потребляется в количестве 0,05 молей на моль преобразованного [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][GENITIVE]].",
		/datum/gas/carbon_dioxide = "[capitalize(GLOB.gas_ru_names[/datum/gas/carbon_dioxide][NOMINATIVE])] потребляется со скоростью 0,75 за тик, ограниченной [GLOB.gas_ru_names[/datum/gas/plasma][INSTRUMENTAL]] и [GLOB.gas_ru_names[/datum/gas/agent_b][INSTRUMENTAL]].",
		/datum/gas/plasma = "[capitalize(GLOB.gas_ru_names[/datum/gas/plasma][NOMINATIVE])] потребляется со скоростью 0,25 за тик, ограниченной [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][INSTRUMENTAL]] и [GLOB.gas_ru_names[/datum/gas/agent_b][INSTRUMENTAL]].",
		/datum/gas/oxygen = "[capitalize(GLOB.gas_ru_names[/datum/gas/oxygen][NOMINATIVE])] производится в количестве 1 моль на моль преобразованного [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][GENITIVE]].",
		GAS_REACTION_FACTOR_TEMPERATURE = "Может происходить только выше [AGENT_B_CONVERSION_TEMPERATURE]K.",
		GAS_REACTION_FACTOR_ENERGY = "[AGENT_B_CONVERSION_ENERGY] джоулей энергии выделяется на каждый моль преобразованного [GLOB.gas_ru_names[/datum/gas/carbon_dioxide][GENITIVE]].",
	)

