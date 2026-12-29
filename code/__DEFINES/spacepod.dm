/// Speed modifier for gravity area
#define POD_GRAVITY_SPEED_MOD 2 // multiplayer (2x slowler)
/// Slowest spacepod speed in pixels per tick (50% faster than the original 0.64 px/tick)
#define POD_MOVE_MIN_SPEED_PX 0.96
/// Fastest spacepod speed in pixels per tick (50% faster than the original 16 px/tick)
#define POD_MOVE_MAX_SPEED_PX 24
/// Speed coefficient for calculate current speed from thrust and mass (lesser - high speed, greater - slow speed)
#define POD_SPEED_COEFF 7
/// Time in seconds for the pod to accelerate from rest to its engine target speed
#define POD_ACCELERATION_TIME 1.8
/// Spacepod hull rotation speed in degrees per second
#define POD_ROTATION_SPEED 120
/// Velocity in pixels per second below which it is treated as zero
#define POD_VELOCITY_STOP_EPSILON 0.1
/// Key that rotates the pod hull counterclockwise
#define POD_ROTATE_LEFT_KEY "Q"
/// Key that rotates the pod hull clockwise
#define POD_ROTATE_RIGHT_KEY "E"
/// Offset kept inside the current tile when movement is blocked, in pixels
#define POD_TILE_BOUNDARY_EPSILON 0.01
/// How many ticks a movement input stays valid without a refresh from the pilot
#define POD_INPUT_TIMEOUT_TICKS 2
/// Minimum interval between vertical movement attempts
#define POD_ZMOVE_COOLDOWN (0.25 SECONDS)

/// Eject occupant from spacepod from outside by grab attack
#define POD_OCCUPANT_EJECT_DURATION (5 SECONDS)
/// Passenger loading from outside by drag and drop
#define POD_OCCUPANT_INSERT_DURATION (5 SECONDS)
/// Passenger or pilot enter into spacepod duration
#define POD_ENTER_DURATION (4 SECONDS)

#define POD_MODULE_FIRE_DAMAGE 5
#define POD_MODULE_HIT_CHANCE_SMALL 5
#define POD_MODULE_HIT_CHANCE_NORMAL 10
#define POD_MODULE_HIT_CHANCE_LARGE 20
#define POD_MODULE_HIT_CHANCE_EXTRA_LARGE 50
#define POD_HULL_HIT_CHANCE 15

// Spacepod modules slots
#define SPACEPOD_MODULE_SLOT_ENGINE "engine"
#define SPACEPOD_MODULE_SLOT_APU "apu"
#define SPACEPOD_MODULE_SLOT_BATTERY "battery"
#define SPACEPOD_MODULE_SLOT_FUEL_TANK "fuel_tank"
#define SPACEPOD_MODULE_SLOT_FUEL_PUMP "fuel_pump"
#define SPACEPOD_MODULE_SLOT_GYRO "gyro"
#define SPACEPOD_MODULE_SLOT_WEAPON "weapon"
#define SPACEPOD_MODULE_SLOT_ARMOR "armor"
#define SPACEPOD_MODULE_SLOT_MISC "misc"

/// Module name can be changed with a multitool
#define MODULE_RENAME_NAME (1<<0)
/// Module caption can be changed with a multitool
#define MODULE_RENAME_CAPTION (1<<1)

/// List of spacepod module slots
GLOBAL_LIST_INIT(pod_slots, list(
	SPACEPOD_MODULE_SLOT_ENGINE, SPACEPOD_MODULE_SLOT_APU, SPACEPOD_MODULE_SLOT_BATTERY,
	SPACEPOD_MODULE_SLOT_FUEL_TANK, SPACEPOD_MODULE_SLOT_FUEL_PUMP, SPACEPOD_MODULE_SLOT_GYRO,
	SPACEPOD_MODULE_SLOT_WEAPON, SPACEPOD_MODULE_SLOT_ARMOR, SPACEPOD_MODULE_SLOT_MISC,
))

/// Armor plate modules by one engine
#define POD_ARMOR_PLATE_BY_ENGINE 3
/// Passenger seats by one engine
#define POD_PASSENGERS_BY_ENGINE 1
/// Max engines for pod
#define POD_MAX_ENGINES 5
/// Max fuel tanks for pod
#define POD_MAX_FUEL_TANKS 5

/// Spacepod frame mass in kg
#define POD_FRAME_MASS 300

/// Spacepod fuel coefficient
#define POD_FUEL_COEFFICIENT 20
/// Spacepod power coefficient
#define POD_POWER_COEFFICIENT 0.25
/// Distance from the pod center to each wing's firing origin, in pixels
#define POD_WEAPON_WING_OFFSET 16

/// Engine idle RPM ratio
#define POD_ENGINE_IDLE_RPM_RATIO 0.3
/// Fraction of max RPM gained per second while actively thrusting (from 30% idle to 100% in ~4.7 s)
#define POD_ENGINE_THROTTLE_RPM_GAIN 0.15
/// Time without movement before engine RPM starts falling back to idle
#define POD_ENGINE_IDLE_DELAY (3 SECONDS)

/// Min battery percent per EMP
#define POD_EMP_BATTERY_DRAIN_MIN 10
/// Max battery percent per EMP
#define POD_EMP_BATTERY_DRAIN_MAX 20
/// Base chance per module to be disabled by EMP
#define POD_EMP_MODULE_DISABLE_CHANCE 30

/// APU RPM provider is not selected
#define POD_RPM_PROVIDER_NONE "Не передавать"


/// List of active trackers
GLOBAL_LIST_EMPTY(pod_trackers)
