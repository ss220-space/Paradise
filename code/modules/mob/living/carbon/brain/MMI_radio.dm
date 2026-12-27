/obj/item/mmi_radio_upgrade
	name = "MMI radio upgrade"
	gender = MALE
	desc = "Обеспечивает радиосвязь при установке непосредственно в НКИ или через корпус робота."
	icon = 'icons/obj/module.dmi'
	icon_state = "cyborg_upgrade1"
	origin_tech = "programming=3;biotech=2;engineering=2"

/// Returns the six default Russian case forms.
/obj/item/mmi_radio_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "модуль радиосвязи НКИ",
		GENITIVE = "модуля радиосвязи НКИ",
		DATIVE = "модулю радиосвязи НКИ",
		ACCUSATIVE = "модуль радиосвязи НКИ",
		INSTRUMENTAL = "модулем радиосвязи НКИ",
		PREPOSITIONAL = "модуле радиосвязи НКИ",
	)
