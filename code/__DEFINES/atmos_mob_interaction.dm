//The proportion of oxygen needed for metabolism compared to pluoxium. (Pluoxium is this many times efficient as oxygen)
#define PLUOXIUM_PROPORTION 8

//Defines for N2O and Healium euphoria moodlets
#define EUPHORIA_INACTIVE 0
#define EUPHORIA_ACTIVE 1
#define EUPHORIA_LAST_FLAG 2

/// Return this from a while_present proc to call its on_loss version, if one exists
/// Useful for doing "we're done" effects without duped code
#define BREATH_LOST 1

#define MIN_TOXIC_GAS_LUNG_DAMAGE 0.1
#define MAX_TOXIC_GAS_LUNG_DAMAGE 15

/// The multiplier that sets the speed when adjusting the difference between two body temperatures.
#define BODYTEMP_STANDARD_CHANGE_RATE 0.06
/// The multiplier that sets the speed for body core temperature to normalize towards default.
#define BODYTEMP_CORE_CHANGE_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 0.25)
/// Rate of body heat transfer from skin to core
#define BODYTEMP_SKIN_CORE_CHANGE_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 0.65)
/// Rate of body heat transfer from core to skin
#define BODYTEMP_CORE_SKIN_CHANGE_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 0.75)
/// Rate of body heat transfer from area to skin
#define BODYTEMP_AREA_SKIN_CHANGE_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 0.85)
/// Rate of body heat transfer by space suits
#define BODYTEMP_SUIT_CHANGE_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 1.35)

/// The body temperature limit the human body can take before it will take wound damage.
#define BODYTEMP_HEAT_WOUND_LIMIT (BODYTEMP_NORMAL + 90) // 400.5 k
/// The modifier on cold damage limit hulks get ontop of their regular limit
#define BODYTEMP_HULK_COLD_DAMAGE_LIMIT_MODIFIER 25

/// The amount of damage someone takes when in a low pressure area scales up over time, starting at BASE_LOW_PRESSURE_DAMAGE, up to MAX_LOW_PRESSURE_DAMAGE.
#define BASE_LOW_PRESSURE_DAMAGE 2
#define MAX_LOW_PRESSURE_DAMAGE (BASE_LOW_PRESSURE_DAMAGE * 2.5)

/// Wind pushes the same movable at most once per this much game time (4 air cycles of 250 ms before the cycle got shorter).
#define AIR_PUSH_COOLDOWN (1 SECONDS)

#define MIASMA_CORPSE_MOLES 0.02
