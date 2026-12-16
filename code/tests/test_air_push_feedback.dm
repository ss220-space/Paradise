// What a mob hears and reads when the wind pushes it: one sound per AIR_PUSH_SOUND_COOLDOWN and one chat line per AIR_PUSH_CHAT_COOLDOWN of game time, whatever the air cycle length.

/// Sound and chat at one moment: the cooldowns, no chat on a stagger, the volume.
/datum/unit_test/room_test/air_push_force/feedback

/datum/unit_test/room_test/air_push_force/feedback/run_cases()
	// Two slips at the same moment: one sound, one chat line.
	var/mob/living/carbon/human/air_push_probe/slipper = make_probe()
	expect(push(slipper, 2500), AIR_PUSH_SLIP, "a standing human at r = 2.5")
	expect(push(slipper, 2500), AIR_PUSH_SLIP, "a standing human at r = 2.5 again")
	expect(slipper.sounds, 1, "sounds of two slips at the same moment")
	expect(slipper.chats, 1, "chat lines of two slips at the same moment")
	expect(slipper.last_volume, 55, "the volume of the wind at r = 2.5")

	// A stagger is heard but gets no chat line.
	var/mob/living/carbon/human/air_push_probe/staggered = make_probe()
	expect(push(staggered, 1000), AIR_PUSH_STAGGER, "a standing human at r = 1")
	expect(staggered.sounds, 1, "sounds of a stagger")
	expect(staggered.chats, 0, "chat lines of a stagger")

	// A throw gets its own chat line, and a slip right after it none.
	var/mob/living/carbon/human/air_push_probe/thrown = make_probe()
	expect(push(thrown, 96820), AIR_PUSH_THROW, "a standing human next to a fresh breach")
	expect(thrown.chats, 1, "chat lines of a throw")
	expect(thrown.last_volume, 80, "the volume of the wind next to a fresh breach")
	expect(push(thrown, 2500), AIR_PUSH_SLIP, "the thrown human at r = 2.5 right after")
	expect(thrown.chats, 1, "chat lines of a slip right after a throw")

/// The sound and chat cooldowns run on game time: a mob pushed every server tick and one pushed every third tick
/// hear and read the same number of times over the same 3.9 game seconds.
/datum/unit_test/room_test/air_push_force/feedback_rate

/datum/unit_test/room_test/air_push_force/feedback_rate/run_cases()
	var/mob/living/carbon/human/air_push_probe/every_tick = make_probe()
	var/mob/living/carbon/human/air_push_probe/every_third = make_probe()
	var/start = world.time
	var/ticks = 0
	while(world.time - start < 3.9 SECONDS)
		push(every_tick, 2500)
		if(ticks % 3 == 0)
			push(every_third, 2500)
		ticks++
		sleep(world.tick_lag)
	// Sounds at 0 and 2 s, chat lines at 0 and 3 s.
	expect(every_tick.sounds, 2, "sounds of a mob pushed every tick for 3.9 s")
	expect(every_third.sounds, 2, "sounds of a mob pushed every third tick for 3.9 s")
	expect(every_tick.chats, 2, "chat lines of a mob pushed every tick for 3.9 s")
	expect(every_third.chats, 2, "chat lines of a mob pushed every third tick for 3.9 s")
