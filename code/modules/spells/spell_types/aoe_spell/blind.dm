/datum/action/cooldown/spell/aoe/blind
	name = "Слепота"
	english_name = "Blind"
	desc = "Это заклинание ненадолго ослепляет людей рядом с вами и не требует мантии мага."
	school = SCHOOL_TRANSMUTATION
	button_icon_state = "blind"
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC
	invocation = "STI KALY"
	invocation_type = INVOCATION_WHISPER
	cooldown_time = 30 SECONDS
	cooldown_reduction_per_rank = 1.2 SECONDS
	max_targets = 10
	aoe_radius = 10
	targeting_type = /datum/aoe_targeting/living

/datum/action/cooldown/spell/aoe/blind/cast_on_thing_in_aoe(mob/living/victim, atom/caster)
	if(victim.can_block_magic(antimagic_flags))
		return
	victim.AdjustEyeBlind(8 SECONDS)
	to_chat(victim, span_notice_alt("Your eyes cry out in pain!"))
