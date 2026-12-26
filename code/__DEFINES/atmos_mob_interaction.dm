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

/// Wind push pause on one movable: a stagger waits all of it after the last push, a slip or throw half (see apply_air_push()).
#define AIR_PUSH_COOLDOWN (1 SECONDS)

// Wind push by force against grip: F = scale * q, with q = |flow|^2 * MOLES_CELLSTANDARD / moles the dynamic pressure of MILLA's
// reported flow (in tiles of standard air per second), R = mass * gravity * grip, outcome by r = F / R.
// The scale, the r thresholds and the throw cap are config entries; these are their code defaults, measured on a 1-tile
// breach at AIR_BREACH_SPEED 1 and AIR_PULL 1: a standing human is thrown next to the hole, slips 2-3 tiles away, staggers further out.
#define AIR_PUSH_FORCE_SCALE_DEFAULT 2.5
/// At this r a mob hears the wind.
#define AIR_PUSH_R_SOUND_DEFAULT 0.25
/// At this r a movable staggers: one step, at most once per AIR_PUSH_COOLDOWN.
#define AIR_PUSH_R_STAGGER_DEFAULT 0.5
/// At this r a movable slips: one step at most once per half AIR_PUSH_COOLDOWN, a standing mob without no-slip falls.
#define AIR_PUSH_R_SLIP_DEFAULT 2
/// At this r a movable is thrown along the wind.
#define AIR_PUSH_R_THROW_DEFAULT 12
/// Wind throws per game second on the whole server; above it a throw becomes a slip.
#define AIR_PUSH_THROW_CAP_DEFAULT 100
/// The unused throw budget carries over up to this many seconds' worth, so one air cycle never spends more than that.
#define AIR_PUSH_THROW_CARRY (0.25 SECONDS)
/// A mob hears the wind on itself at most once per this much game time.
#define AIR_PUSH_SOUND_COOLDOWN (2 SECONDS)
/// A mob gets a chat line about a slip or a throw at most once per this much game time.
#define AIR_PUSH_CHAT_COOLDOWN (3 SECONDS)
/// The moles a wind record's dynamic pressure divides by at the least, as MILLA's WIND_REPORT_MOLES_MIN.
#define AIR_PUSH_MOLES_MIN 0.001
/// A wind with less dynamic pressure than this is only drawn and pushes nothing, whatever AIR_PULL is.
#define AIR_PUSH_MIN_STRENGTH 240

/// How opaque the wind is drawn when it is just strong enough to show, and where a standing human staggers and slips; it is opaque where one is thrown.
#define WIND_ALPHA_DRIFT 64
#define WIND_ALPHA_STAGGER 140
#define WIND_ALPHA_SLIP 191
/// A drawn wind changes its opacity only when it is off by this much, so a steady wind sends clients nothing.
#define WIND_ALPHA_STEP 8
/// How long the drawn wind takes to vanish.
#define WIND_FADE_TIME (0.3 SECONDS)

/// Gravity never counts as less than this, so an atom in no gravity still has some grip.
#define AIR_PUSH_MIN_GRAVITY 0.05
/// Grip factors of a living mob, multiplied together.
#define AIR_PUSH_GRIP_WALKING 1.5
#define AIR_PUSH_GRIP_LYING 3
#define AIR_PUSH_GRIP_NO_SLIP 2
/// Magboots and innate gravity negation; gravity then counts as at least 1. They hold next to a 1-tile breach in a room at 1 atm at AIR_BREACH_SPEED 1 and AIR_PULL 1.
#define AIR_PUSH_GRIP_NEGATES_GRAVITY 300

/// A wind throw goes AIR_PUSH_THROW_RANGE_MIN tiles at the throw line and grows linearly to AIR_PUSH_THROW_RANGE_MAX
/// at AIR_PUSH_THROW_RANGE_FULL times the line, rounded.
#define AIR_PUSH_THROW_RANGE_MIN 2
#define AIR_PUSH_THROW_RANGE_MAX 7
#define AIR_PUSH_THROW_RANGE_FULL 3
/// A wind throw's speed is r / AIR_PUSH_THROW_SPEED_DIVISOR, rounded, from 1 to AIR_PUSH_THROW_SPEED_MAX.
#define AIR_PUSH_THROW_SPEED_DIVISOR 4
#define AIR_PUSH_THROW_SPEED_MAX 4
/// A wind throw knocks a living mob down for this long.
#define AIR_PUSH_THROW_KNOCKDOWN (2 SECONDS)
/// A slip knocks a standing mob down for r * AIR_PUSH_SLIP_KNOCKDOWN_PER_R, within these bounds.
#define AIR_PUSH_SLIP_KNOCKDOWN_PER_R (0.5 SECONDS)
#define AIR_PUSH_SLIP_KNOCKDOWN_MIN (1 SECONDS)
#define AIR_PUSH_SLIP_KNOCKDOWN_MAX (2 SECONDS)
/// A push with r over 1 slows a living mob against the wind for this long,
#define AIR_PUSH_SLOW_DURATION (1 SECONDS)
/// by (r - 1) * AIR_PUSH_SLOW_PER_STRENGTH, up to AIR_PUSH_SLOW_MAX.
#define AIR_PUSH_SLOW_PER_STRENGTH 10
#define AIR_PUSH_SLOW_MAX 10

/// Outcomes of a wind push.
#define AIR_PUSH_NONE 0
#define AIR_PUSH_STAGGER 1
#define AIR_PUSH_SLIP 2
#define AIR_PUSH_THROW 3

/// Total moles in a MILLA interesting-tile record at `offset`, summed in the order copy_from_milla() fills a mixture, so it matches total_moles().
#define MILLA_RECORD_TOTAL_MOLES(record, offset) (\
	record[(offset) + MILLA_INDEX_OXYGEN] + record[(offset) + MILLA_INDEX_NITROGEN] + record[(offset) + MILLA_INDEX_CARBON_DIOXIDE] \
	+ record[(offset) + MILLA_INDEX_PLASMA] + record[(offset) + MILLA_INDEX_WATER_VAPOR] + record[(offset) + MILLA_INDEX_HYPER_NOBLIUM] \
	+ record[(offset) + MILLA_INDEX_NITROUS_OXIDE] + record[(offset) + MILLA_INDEX_NITRIUM] + record[(offset) + MILLA_INDEX_TRITIUM] \
	+ record[(offset) + MILLA_INDEX_BZ] + record[(offset) + MILLA_INDEX_PLUOXIUM] + record[(offset) + MILLA_INDEX_MIASMA] \
	+ record[(offset) + MILLA_INDEX_FREON] + record[(offset) + MILLA_INDEX_HYDROGEN] + record[(offset) + MILLA_INDEX_HEALIUM] \
	+ record[(offset) + MILLA_INDEX_PROTO_NITRATE] + record[(offset) + MILLA_INDEX_ZAUKER] + record[(offset) + MILLA_INDEX_HALON] \
	+ record[(offset) + MILLA_INDEX_HELIUM] + record[(offset) + MILLA_INDEX_ANTINOBLIUM] + record[(offset) + MILLA_INDEX_AGENT_B])

#define MIASMA_CORPSE_MOLES 0.02
