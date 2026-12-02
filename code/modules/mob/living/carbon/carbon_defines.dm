/mob/living/carbon
	abstract_type = /mob/living/carbon
	gender = MALE
	pressure_resistance = 15
	mobility_flags = MOBILITY_FLAGS_CARBON_DEFAULT
	blood_volume = BLOOD_VOLUME_NORMAL
	rotate_on_lying = TRUE
	pull_hand = null
	throw_range = 3
	blocks_emissive = EMISSIVE_BLOCK_NONE
	var/list/stomach_contents
	var/list/processing_patches
	var/list/internal_organs	= list()
	var/list/internal_organs_slot	= list()	//Same as above, but stores "slot ID" - "organ" pairs for easy access.

	var/life_tick = 0      // The amount of life ticks that have processed on this mob.

	var/obj/item/legcuffed = null  //Same as handcuffs but for legs. Bear traps use this.

	var/obj/item/head = null
	var/obj/item/clothing/suit/wear_suit = null		//TODO: necessary? Are they even used? ~Carn

	var/mob/living/simple_animal/borer/borer = null

	//Active emote/pose
	var/pose = null

	var/pulse = PULSE_NORM	//current pulse level

	/// Last mind to control this mob, for blood-based cloning
	var/datum/mind/last_mind = null

	var/co2overloadtime = null
	var/dreaming = 0 //How many dream images we have left to send
	var/nightmare = 0

	/// Used for wishgranter see wildwest.dm
	var/revival_in_progress = FALSE
	/// Just a timer stamp for [/mob/living/carbon/relaymove]
	var/last_stomach_attack
	///Whether or not the mob is currently handcuffed, defined as the handcuff item restraining them
	var/obj/item/restraints/handcuffs/handcuffed = null
	///used to track how many times the mob has tried breaking away from their handcuffs since being cuffed. Reset to zero in update_handcuffed()
	var/cuff_breakout_attempts = 0

	var/last_pain_message = ""
	COOLDOWN_DECLARE(pain_cd)

	var/list/overlays_standing[TOTAL_LAYERS]

	/// Obscured hide flags (hideflags that can't be seen AND can't be interacted with)
	var/obscured_slots = NONE
	/// Covered hide flags (hideflags that can be seen, BUT can't be interacted with)
	var/covered_slots = NONE

	/// This is used to determine if the mob failed a breath. If they did fail a breath, they will attempt to breathe each tick, otherwise just once per 4 ticks.
	var/failed_last_breath = FALSE
	/// Sound loop for breathing when using internals
	var/datum/looping_sound/breathing/breathing_loop

	/// Protection (insulation) from the heat, Value 0-1 corresponding to the percentage of protection
	var/heat_protection = 0 // No heat protection
	/// Protection (insulation) from the cold, Value 0-1 corresponding to the percentage of protection
	var/cold_protection = 0 // No cold protection

/mob/living/carbon/vv_edit_var(var_name, var_value)
	switch(var_name)
		if(NAMEOF(src, handcuffed))
			set_handcuffed(var_value)
			. = TRUE

	if(!isnull(.))
		datum_flags |= DF_VAR_EDITED
		return

	return ..()
