/*
Wanderer: while no target is present, Vazz explores the accessible areas of Lavaland. He has no fixed patrol route:
a new area is selected each time (with a preference for less frequented locations), the entire route is planned
(vazz_nav_plan), and if rock blocks the way, he carves a passage with his crusher. His GPS signal moves, the ground
rumbles with a dull vibration, and only then does he appear.

His territory is restricted: X must not exceed 90, Y must not exceed 195 (beyond these boundaries are the Necropolis,
Ash Walker settlement, outpost, and penal colony).
The exception is an initiated fight: Vazz can pursue whoever attacked him beyond these boundaries. He ignores everyone
else outside his territory and returns to it after combat.

Vazz's non-combat activities:
— Rescue: in normal mode, Vazz detects dead players at any distance (as long as they are within his territory).
	He travels to their bodies (digging through rock if necessary) and only then teleports them to the station.
	He does not rescue Ash Walkers (either type).
— Tunnels: rock is only broken through when there is no other way forward; existing passable routes are neither
	widened nor duplicated.
— Feeding: an injured Vazz feeds on nearby ordinary fauna corpses (see VAZZ_FEED_*). He does not seek out or kill
	living fauna.

If Vazz ends up on the station, he stays peaceful and wanders nearby while station_pacifism is on: he only fights those who attacked him (see vazz_can_harm).
Any task is interrupted immediately as soon as Vazz detects a target: combat always takes priority.

Crusher: the only ability used by the AI while patrolling, and the effect of the player's "Crusher" action, is a
destabilizer shot (shared cooldown: 2.5 seconds). His neutrality toward Kidans, body evacuation, arena lightning,
and combat against multiple players are documented in their respective procedures
(vazz_can_harm, vazz_death_watch_tick, vazz_arena_thunder_wave, vazz_select_attack_target).

Main attack sequence: charge -> skull blasters -> hounds -> cross discharge -> teleport shot.
After each attack, Vazz has a melee window: as long as the target is nearby, he keeps fighting instead of launching
the next attack.

Hounds: Vazz summons infected swarm of hounds (normal mode 2, hard mode 4) on the ground ahead of the players. Every infected swarm of hounds is
assigned its own target (vazz_distribute_targets) and keeps it for its whole life. They crawl in short steps along a winding
path, re-aim only periodically with limited turning, lunge once when they reach their target and vanish. See vazz_hounds_attack.

Priority actions outside the sequence:
— Charge: when the target is far away and the ability is ready.
— Teleport shot: when a player stays at point-blank range for too long (Vazz retreats and fires).
— Arena: below 50% health, used ONCE (6 waves). Vazz takes position in front of the arena and becomes
	invulnerable for its duration.
	In hard mode, the arena is 8 waves long and repeats, but never sooner than VAZZ_ARENA_DOWNTIME after the previous
	arena has completely finished.
	Waves: skull beams, projectile fans, and barrage fire with safe lanes. The energy-grid attack has been removed from the arena.
	A player who was inside the arena and leaves it alive during the encounter triggers a one-time retaliation
	(vazz_arena_escape_enrage).
— Blood Leap (outside the arena only, own cooldown): Vazz marks a landing turf, disappears, launches white
	orbs around the target area, and the orbs form a crossing beam web before he lands with a slam. See vazz_blood_leap_attack.
— Melee: regular attacks.

Second phase (after the arena): Vazz no longer retreats from players who stay close (the teleport shot triggered by
prolonged melee combat is disabled). He maintains his melee window for longer, uses charge to close the distance
from a shorter range, and performs the teleport shot as a short hop (2–3 tiles). The main attack sequence remains
unchanged.

Final attack (health at 30% or lower, never on the station): Vazz calls Shadow Bubblegum. While it fights,
Shadow Bubblegum attacks autonomously. Vazz supports it with skull blasters, hounds and cross discharges, blinking
near the companion if they become separated. Each participant is tracked separately: one escape does not interrupt the encounter
while another player remains. If everybody escapes alive, Vazz restores 2000 health and may summon the shadow again
after the retry cooldown. Once the duo defeats a participant, the final attack is spent. See vazz_duo_summon and
vazz_duo_coordinate.

Pose sprites are stored in icons/mob/lavaland/vazz.dmi. During the final attack Vazz floats above a rotating blood circle:
his flying sprite (vazz_fly_bloody, also in vazz.dmi) is a separate visual object that animate() lifts, sways and lowers,
while the mob itself stays on its tile (so its health bar stays put) and is hidden. The flight lasts until
vazz_duo_cleanup() ends the final phase. Missing states are skipped safely.

Each beam deals damage ONCE, at the moment of discharge, to the tiles recorded at the beginning of its telegraph.
There are no repeating damage timers, so the same beam cannot hit a target more than once.

Enraged mode (hard mode): players are affected by the existing /datum/status_effect/bubblegum_curse
(they cannot escape from the boss). This is a temporary solution until Vazz gets his own status effect.

Difficulty: Insane
*/

#define VAZZ_ATTACK_CHARGE 1
#define VAZZ_ATTACK_CROSS 2
#define VAZZ_ATTACK_SHOT 3
#define VAZZ_ATTACK_BLASTERS 4
#define VAZZ_ATTACK_ARENA 5
/// Manual control only: destabilizer shot.
#define VAZZ_ATTACK_CRUSHER 6
/// Infected swarm of hounds hounds (also part of the main sequence).
#define VAZZ_ATTACK_HOUNDS 7
/// A leap, orb volley and crossing beam web outside the arena.
#define VAZZ_ATTACK_BLOOD_LEAP 8

/// Number of consecutive melee engagements before the next attack becomes a teleport shot.
#define VAZZ_MELEE_STREAK_LIMIT 3
/// Melee window after each attack.
#define VAZZ_MELEE_WINDOW (3 SECONDS)
/// Distance within which a target is considered close enough for the melee window.
#define VAZZ_MELEE_WINDOW_DISTANCE 2
/// Swat: while Vazz is busy attacking, he hits everyone standing at point-blank range (once every VAZZ_SWAT_INTERVAL).
#define VAZZ_SWAT_DAMAGE 20
#define VAZZ_SWAT_INTERVAL (1 SECONDS)
/// TRUE — swat remains active during attack recovery (as in the original version).
/// FALSE — recovery becomes a fair attack window: a player who reads the windup and approaches does not get swatted.
#define VAZZ_SWAT_DURING_RECOVERY TRUE
/// Punish window at the end of a complete charge series: Vazz stands still, does not swat and does not attack.
/// It is deliberately not scaled by vazz_time(): it must stay about 3 seconds in every mode.
#define VAZZ_CHARGE_PUNISH_WINDOW (3 SECONDS)

// Patrol
#define VAZZ_PATROL_TICK (2 SECONDS)
/// How long Vazz keeps combat priority if the hostile AI temporarily drops its target.
#define VAZZ_COMBAT_REACQUIRE_GRACE (10 SECONDS)
#define VAZZ_PATROL_PAUSE_MIN (3 SECONDS)
#define VAZZ_PATROL_PAUSE_MAX (7 SECONDS)
/// Number of consecutive ticks without movement before Vazz is considered stuck.
#define VAZZ_PATROL_STUCK_LIMIT 3
#define VAZZ_PATROL_ARRIVE_DISTANCE 1
/// Hard mode: chance for the next patrol destination to be the nearest player, and the maximum range of this hunt.
#define VAZZ_PATROL_HUNT_CHANCE 40
#define VAZZ_PATROL_HUNT_RANGE 45
/// Ground tremors caused by footsteps: message range and camera shake range.
#define VAZZ_TREMOR_RANGE 14
#define VAZZ_TREMOR_CAMERA_RANGE 7

// Territory is determined by map area types, not by a coordinate rectangle.
/// How long Vazz remembers who attacked him and can pursue them beyond his territory.
#define VAZZ_ATTACKER_MEMORY (5 MINUTES)

// Navigation
/// Number of tiles the path planner processes during a single calculation.
#define VAZZ_NAV_MAX_NODES 1500
/// Number of exit-search nodes processed per patrol tick.
#define VAZZ_ESCAPE_NODES_PER_TICK 1000
/// During escape mode, the patrol controller resumes searching more frequently without blocking a single server tick.
#define VAZZ_ESCAPE_TICK (1 SECONDS)
/// Delay before retrying to find an exit if no connected route is currently available.
#define VAZZ_ESCAPE_RETRY_DELAY (10 SECONDS)
/// Maximum duration of an entire escape attempt, including replanning after each destroyed rock.
#define VAZZ_ESCAPE_SESSION_TIMEOUT (2 MINUTES)
/// Maximum number of rock tiles Vazz can destroy during a single escape attempt.
#define VAZZ_ESCAPE_MAX_DIGS 10
/// Number of complete searches without finding an exit before abandoning a position known to be isolated.
#define VAZZ_ESCAPE_NO_ROUTE_LIMIT 2
/// Maximum time allowed for a single escape route.
#define VAZZ_ESCAPE_GOAL_TIMEOUT (90 SECONDS)
/// Emergency direct tunneling is enabled if the regular search fails to find a route within this time.
#define VAZZ_NAV_FALLBACK_DELAY (10 SECONDS)
/// Emergency tunneling cannot continue indefinitely.
#define VAZZ_NAV_FALLBACK_TIMEOUT (60 SECONDS)
/// Maximum number of different rock tiles during a single emergency tunneling attempt.
#define VAZZ_NAV_FALLBACK_MAX_DIGS 10
/// Fixed-point route costs: an ordinary step is 2 and a rock tile is 3 (1.5 steps), so bucket indices stay integers.
#define VAZZ_NAV_STEP_COST 2
#define VAZZ_NAV_DIG_COST 3
/// How far from an unsafe teleport destination a safe replacement is looked for.
#define VAZZ_SAFE_BLINK_RADIUS 3
/// How far Vazz can be moved to get off lava.
#define VAZZ_LAVA_RECOVERY_RADIUS 7
/// Pause before looking again if there was no safe cell around.
#define VAZZ_LAVA_RECOVERY_RETRY (1 SECONDS)
/// How far ahead Vazz moves in a straight line during a single navigation step.
#define VAZZ_NAV_LOOKAHEAD 20
/// Delay before retrying pathfinding after a failure. An active path is not rebuilt until it is lost or blocked.
#define VAZZ_NAV_REPLAN_TIME (8 SECONDS)
/// Number of consecutive times a path must get stuck before the destination is considered unreachable.
#define VAZZ_NAV_STUCK_EVENTS 3
/// A tile Vazz failed to enter is considered blocked for this duration.
#define VAZZ_NAV_BLOCK_TIME (2 MINUTES)
/// An unreachable destination is not selected again for this duration.
#define VAZZ_NAV_BAD_GOAL_TIME (3 MINUTES)
/// Maximum time Vazz spends pursuing a single destination.
#define VAZZ_NAV_GOAL_TIMEOUT (3 MINUTES)
/// Maximum number of diggable tiles allowed per route: exploration and rescue/return/pursuit.
#define VAZZ_NAV_MAX_DIGS_EXPLORE 10

#define VAZZ_NAV_MAX_DIGS_RESCUE 20
/// Result of vazz_nav_plan (nav_plan_status).
#define VAZZ_PLAN_FOUND 0
/// Node limit reached: this does NOT prove that the destination is unreachable.
#define VAZZ_PLAN_LIMIT 1
/// All reachable tiles have been searched (with digging allowed), but the destination was not found: it is physically unreachable.
#define VAZZ_PLAN_NO_ROUTE 2
/// A route exists, but requires more diggable tiles than allowed (does not prove isolation).
#define VAZZ_PLAN_DIG_LIMIT 3
/// The computation budget for this tick has been exhausted; the search is deferred until the next tick.
#define VAZZ_PLAN_DEFERRED 4
/// Total number of A* nodes that can be processed during one patrol tick (enough for one complete search).
#define VAZZ_NAV_TICK_BUDGET 1500
/// Total node limit of one A* stage resumed across ticks. Reaching it does not prove there is no route.
#define VAZZ_NAV_SEARCH_MAX_NODES 6000
/// A suspended search older than this is restarted, the terrain may have changed.
#define VAZZ_NAV_SEARCH_LIFETIME (30 SECONDS)
/// Delay before the next portion of a suspended search, instead of waiting for a whole patrol tick.
#define VAZZ_NAV_RESUME_DELAY (0.2 SECONDS)
/// Number of consecutive destinations whose reachable areas have been fully searched before Vazz is considered trapped in an isolated area.
#define VAZZ_NAV_ISOLATED_CONFIRM 2
/// Limited wait for a trapped Vazz: no search is repeated until the next check.
#define VAZZ_NAV_ISOLATED_WAIT (60 SECONDS)
/// A new emergency tunneling attempt cannot start until this cooldown has elapsed after a failed attempt.
#define VAZZ_NAV_FALLBACK_COOLDOWN (60 SECONDS)
/// After abandoning an escape attempt from a restricted area, another attempt cannot begin before this delay.
#define VAZZ_ESCAPE_ABANDON_WAIT (2 MINUTES)
/// Number of consecutive exploration attempts without finding a destination before the planner forgets unreachable destinations and blocked tiles.
#define VAZZ_EXPLORE_FAIL_LIMIT 3

// Territory exploration
#define VAZZ_EXPLORE_CELL 10
#define VAZZ_EXPLORE_RADIUS 28
#define VAZZ_EXPLORE_MIN_DISTANCE 8
#define VAZZ_EXPLORE_CANDIDATES 12
#define VAZZ_EXPLORE_PLAN_ATTEMPTS 2
/// Number of recently selected areas that cannot be selected again.
#define VAZZ_EXPLORE_RECENT 6

// Station: Vazz is neutral to everyone and simply wanders nearby.
#define VAZZ_STATION_WANDER_RADIUS 6

// Patrol tasks (rescuing dead players, feeding). Vazz does not hunt living fauna.
/// No current task.
#define VAZZ_TASK_IDLE 0
#define VAZZ_TASK_RESCUE 1
#define VAZZ_TASK_FEED 2
#define VAZZ_TASK_SCAN_INTERVAL (5 SECONDS)
#define VAZZ_TASK_SCAN_RANGE 7
/// Maximum time Vazz is allowed to reach a task destination before abandoning the task.
#define VAZZ_TASK_TIMEOUT (15 SECONDS)

// Crusher: destabilizer shot (shared by AI and player).
/// Shared shot cooldown (manual mode and AI).
#define VAZZ_CRUSHER_SHOT_COOLDOWN (2.5 SECONDS)
/// Windup before the first shot of a patrol task.
#define VAZZ_CRUSHER_WINDUP (1.2 SECONDS)
/// How long to wait for the shot result (hit/rock disappeared) before considering the attempt unsuccessful.
#define VAZZ_CRUSHER_RESULT_TIMEOUT (1.5 SECONDS)
/// Manual control only: damage dealt to already marked ordinary fauna per hit. The standard destabilizer
/// deals no damage, only marks the target. The AI does not shoot fauna.
#define VAZZ_CRUSHER_MARKED_DAMAGE 120
/// Number of failed shots Vazz makes at a single rock before deciding it cannot be broken.
#define VAZZ_CRUSHER_ROCK_ATTEMPTS 4
/// Pose used for the destabilizer shot.
#define VAZZ_POSE_CRUSHER "vazz_crusher_bloody"

// Charge series (number of individual charges per attack).
#define VAZZ_CHARGE_SERIES 3
#define VAZZ_CHARGE_SERIES_WOUNDED 4
#define VAZZ_CHARGE_SERIES_ENRAGED 4
#define VAZZ_CHARGE_SERIES_ENRAGED_WOUNDED 5

// Arena lightning
#define VAZZ_THUNDER_DELAY (1.5 SECONDS)
#define VAZZ_THUNDER_DAMAGE 20
#define VAZZ_THUNDER_COUNT 2
#define VAZZ_THUNDER_COUNT_ENRAGED 4
#define VAZZ_THUNDER_EXTRA_COUNT 3
#define VAZZ_THUNDER_EXTRA_COUNT_ENRAGED 5

// Dead player rescue
/// Deaths are checked quickly during combat; idle monitoring runs less often.
#define VAZZ_DEATH_WATCH_TICK (1 SECONDS)
#define VAZZ_DEATH_WATCH_IDLE_TICK (5 SECONDS)
/// Distance from the body at which Vazz opens a portal (only after actually reaching it).
#define VAZZ_RESCUE_DISTANCE 1
/// How long Vazz travels toward a body before abandoning the task.
#define VAZZ_RESCUE_TIMEOUT (5 MINUTES)
/// Retry an unreachable rescue body much sooner than an ordinary exploration goal.
#define VAZZ_RESCUE_RETRY_DELAY (20 SECONDS)
#define VAZZ_EVAC_DELAY (1.5 SECONDS)
/// Radius around the beacon within which a free tile is searched for.
#define VAZZ_EVAC_BEACON_RADIUS 2

// Combat against multiple players
/// Radius within which a player is considered part of the fight.
#define VAZZ_COMBAT_RADIUS 14
#define VAZZ_MARK_DURATION (1.5 SECONDS)
#define VAZZ_MARK_MESSAGE_COOLDOWN (4 SECONDS)
/// Recovery time Vazz receives after a directional attack is cancelled.
#define VAZZ_CANCEL_RECOVERY (0.5 SECONDS)

// Feeding on corpses (the only regular source of healing; no passive regeneration. The one-time arena-escape retaliation also heals a little).
/// Vazz searches for corpses only when his health is at or below this fraction.
#define VAZZ_FEED_HEALTH_THRESHOLD 0.9
/// Fraction of maxHealth restored by a single corpse.
#define VAZZ_FEED_HEAL_FRACTION 0.04
/// Maximum total healing over Vazz's entire lifetime (fraction of maxHealth).
#define VAZZ_FEED_TOTAL_CAP_FRACTION 0.25
#define VAZZ_FEED_TIME (4 SECONDS)
#define VAZZ_FEED_COOLDOWN (60 SECONDS)
/// Vazz never feeds on fauna corpses close to an active Lavaland tendril.
#define VAZZ_FEED_TENDRIL_EXCLUSION_RADIUS 12
/// Size of the feeding "site" grid used to prevent farming: healing at the same site is limited to once every VAZZ_FEED_SITE_COOLDOWN.
#define VAZZ_FEED_SITE_GRID 12
#define VAZZ_FEED_SITE_COOLDOWN (5 MINUTES)

// Second phase (after the arena).
#define VAZZ_PHASE2_MELEE_WINDOW (4.5 SECONDS)
#define VAZZ_PHASE2_CHARGE_FAR_DISTANCE 4
#define VAZZ_PHASE2_CHARGE_COOLDOWN (4 SECONDS)
#define VAZZ_PHASE2_SHOT_BLINK_MIN_DISTANCE 2
#define VAZZ_PHASE2_SHOT_BLINK_MAX_DISTANCE 3

// Poses (visual only; do not affect combat timings).
#define VAZZ_POSE_SHOT_HOP (0.4 SECONDS)
#define VAZZ_POSE_SHOT_FIRE (0.3 SECONDS)

// Cross discharge
#define VAZZ_CROSS_ARM_LENGTH 9
#define VAZZ_CROSS_WINDUP (1.8 SECONDS)
#define VAZZ_FOLLOWUP_WINDUP (1.4 SECONDS)
#define VAZZ_CROSS_RECOVERY (3.0 SECONDS)
#define VAZZ_CROSS_DAMAGE 40

// Charge (inspired by the Legionnaire's charge).
#define VAZZ_CHARGE_LENGTH 6
#define VAZZ_CHARGE_WINDUP (0.9 SECONDS)
#define VAZZ_CHARGE_FOLLOWUP_WINDUP (0.7 SECONDS)
/// Deciseconds per tile during the charge.
#define VAZZ_CHARGE_STEP_TIME 0.5
#define VAZZ_CHARGE_RECOVERY (1.5 SECONDS)
#define VAZZ_CHARGE_COOLDOWN (6 SECONDS)
/// Distance at which charge is used to close the gap.
#define VAZZ_CHARGE_FAR_DISTANCE 8
#define VAZZ_CHARGE_DAMAGE 35
#define VAZZ_CHARGE_THROW_RANGE 4
/// Scale of the charge warning sprite (the 96x96 Legionnaire marker is drawn on every cell of the path, so it is halved).
#define VAZZ_CHARGE_TELEGRAPH_SCALE 0.5
/// Blood spike ring shown during the punish window (purely visual: it deals no damage and does not stun).
#define VAZZ_SPIKE_RING_RADIUS 2
#define VAZZ_SPIKE_RING_COUNT 12
/// Delay between neighbouring spikes of the ring, in deciseconds (the ring erupts in a sweep rather than all at once).
#define VAZZ_SPIKE_RING_STEP 0.4
/// The ring erupts again at this interval for the whole punish window, so the state stays visible.
#define VAZZ_SPIKE_RING_PULSE (1 SECONDS)
/// Tint of the spikes (the shared sprite is white and is meant to be recoloured).
#define VAZZ_BLOOD_COLOR "#9a1f1f"

// Teleport shot (inspired by the Colossus's shot).
#define VAZZ_SHOT_RANGE 10
#define VAZZ_SHOT_WINDUP (1.4 SECONDS)
#define VAZZ_SHOT_RECOVERY (2.0 SECONDS)
#define VAZZ_SHOT_BLINK_MIN_DISTANCE 5
#define VAZZ_SHOT_BLINK_MAX_DISTANCE 7

// Skull blasters
#define VAZZ_BLASTER_COUNT 3
#define VAZZ_BLASTER_RANGE 12
#define VAZZ_BLASTER_MIN_DISTANCE 4
#define VAZZ_BLASTER_MAX_DISTANCE 7
#define VAZZ_BLASTER_WINDUP (1.4 SECONDS)
#define VAZZ_BLASTER_STAGGER (0.4 SECONDS)
/// Distance between neighbouring skull lanes. Beams are one cell wide, so two cells between lanes are always safe.
#define VAZZ_BLASTER_LANE_SPACING 3
/// Length of the cell line a lane is aimed along (only the direction matters; the beam range is VAZZ_BLASTER_RANGE).
#define VAZZ_BLASTER_LANE_AIM 4
#define VAZZ_BLASTER_RECOVERY (2.0 SECONDS)
#define VAZZ_BLASTER_DAMAGE 30
#define VAZZ_SKULL_LEAVE_TIME (0.5 SECONDS)
/// Scale factor for the Legion sprite used as a skull (1 = original 96x96 size).
#define VAZZ_SKULL_SCALE 0.4

// Hounds (inspired by the Hierophant's chasers): infected swarm of hounds, one assigned target each.
#define VAZZ_HOUNDS_COUNT 2
#define VAZZ_HOUNDS_COUNT_ENRAGED 4
/// Time between the start of the attack and the first infected swarm of hounds appearing.
#define VAZZ_HOUNDS_WINDUP (0.9 SECONDS)
/// Hard mode: delay between the two staggered pairs of infected swarm of hounds.
#define VAZZ_HOUNDS_STAGGER (0.8 SECONDS)
#define VAZZ_HOUNDS_RECOVERY (1.5 SECONDS)
#define VAZZ_HOUND_DAMAGE 25
/// Time a freshly appeared infected swarm of hounds lies still (the visual warning) before it starts to crawl. Deliberately not scaled by vazz_time().
#define VAZZ_HOUND_EMERGE_TIME (0.8 SECONDS)
/// Spawn point: this many tiles ahead of the target (further for every later pair) and this many tiles to the side.
#define VAZZ_HOUND_SPAWN_DISTANCE 4
#define VAZZ_HOUND_SPAWN_SIDE 2
#define VAZZ_HOUND_PAIR_SPACING 2
/// A infected swarm of hounds never appears closer to its target than this.
#define VAZZ_HOUND_MIN_SPAWN_DISTANCE 3
/// Deciseconds per step (scaled by vazz_time(), but never below the minimum, so the infected swarm of hounds stay dodgeable).
#define VAZZ_HOUND_STEP_TIME 4
#define VAZZ_HOUND_MIN_STEP_TIME 3
/// Lifetime and movement range limits.
#define VAZZ_HOUND_MAX_STEPS 18
#define VAZZ_HOUND_MAX_RANGE 16
/// Steps between two re-aims, and the largest turn (degrees) a single re-aim can make: the turning is deliberately imperfect.
#define VAZZ_HOUND_RECALC_STEPS 3
#define VAZZ_HOUND_TURN_RATE 50
/// Winding: the path swings by up to this many degrees around the heading; the phase advances by WIND_SPEED degrees per step.
#define VAZZ_HOUND_WIND_AMPLITUDE 55
#define VAZZ_HOUND_WIND_SPEED 70
/// Loop protection: steps without getting closer before the infected swarm of hounds stops winding and heads straight for a few steps; after too many such stalls it gives up.
#define VAZZ_HOUND_STALL_STEPS 6
#define VAZZ_HOUND_FOCUS_STEPS 3
#define VAZZ_HOUND_MAX_STALLS 3
/// Number of consecutive steps with no free cell at all before the infected swarm of hounds gives up.
#define VAZZ_HOUND_MAX_BLOCKED 3
/// The lunge: a visible wind-up, after which the target is hit only if it is still within one tile. A infected swarm of hounds lunges at most this many times.
#define VAZZ_HOUND_LUNGE_TIME (0.5 SECONDS)
#define VAZZ_HOUND_MAX_LUNGES 2
/// Visual: how long the body segments left behind stay visible.
#define VAZZ_HOUND_TAIL_TIME (1.6 SECONDS)
/// Hierophant-style visuals: full-tile, bright and glowing, so a hound is easy to see and to dodge. VAZZ_BLOOD_COLOR is far
/// too dark for this: multiplied with the bright magenta sprite it leaves an almost black tile.
#define VAZZ_HOUND_COLOR "#ff3030"
#define VAZZ_HOUND_LIGHT_RANGE 2
#define VAZZ_HOUND_LIGHT_POWER 2
/// Fallback lifetime of the infected swarm of hounds object: emerging, all steps at the slowest speed, all lunges and a reserve.
#define VAZZ_HOUND_DURATION (VAZZ_HOUND_EMERGE_TIME + VAZZ_HOUND_MAX_STEPS * VAZZ_HOUND_STEP_TIME + VAZZ_HOUND_MAX_LUNGES * VAZZ_HOUND_LUNGE_TIME + 2 SECONDS)

// Arena
#define VAZZ_ARENA_RADIUS 4
/// Total number of waves in one arena. The waves rotate blasters -> projectile fan (+ lightning) -> barrage.
#define VAZZ_ARENA_WAVES_NORMAL 6
/// Hard mode: 2 waves more than normal mode.
#define VAZZ_ARENA_WAVES_ENRAGED (VAZZ_ARENA_WAVES_NORMAL + 2)
#define VAZZ_ARENA_SETUP (1.5 SECONDS)
#define VAZZ_ARENA_WAVE_PERIOD (2.6 SECONDS)
#define VAZZ_ARENA_RECOVERY (3.0 SECONDS)
/// Guaranteed quiet time AFTER an arena has completely finished (setup, waves and recovery). The next arena becomes
/// available at: arena start + total_time + VAZZ_ARENA_DOWNTIME. Deliberately not scaled by vazz_time().
#define VAZZ_ARENA_DOWNTIME (30 SECONDS)
#define VAZZ_ARENA_BLASTERS 4
#define VAZZ_ARENA_BLASTER_WINDUP (1.5 SECONDS)
#define VAZZ_ARENA_BLASTER_DAMAGE 25
#define VAZZ_ARENA_BOLT_SKULLS 4
#define VAZZ_ARENA_BOLT_CHARGE (1.2 SECONDS)
#define VAZZ_BOLT_DAMAGE 15
/// Barrage fire: rows of skulls fire across the arena, leaving safe lanes without beam lines.
#define VAZZ_ARENA_BARRAGE_CHARGE (1.3 SECONDS)
#define VAZZ_ARENA_BARRAGE_BURST 2
#define VAZZ_ARENA_BARRAGE_DELAY (0.5 SECONDS)
#define VAZZ_ARENA_BARRAGE_RANGE (VAZZ_ARENA_RADIUS * 2)
#define VAZZ_ARENA_SAFE_WIDTH 3
#define VAZZ_ARENA_SAFE_WIDTH_ENRAGED 2
/// How often the participants are checked for an escape while the arena waits for the next wave.
#define VAZZ_ARENA_ESCAPE_TICK (0.5 SECONDS)
/// Escape retaliation (see vazz_arena_escape_enrage): rage display before the attack, heal, lanes and fan skulls.
#define VAZZ_ARENA_ESCAPE_DELAY (1 SECONDS)
#define VAZZ_ARENA_ESCAPE_HEAL_FRACTION 0.04
#define VAZZ_ARENA_ESCAPE_LANES 4
#define VAZZ_ARENA_ESCAPE_FAN_SKULLS 3
#define VAZZ_ESCAPE_LIGHT_RANGE 10
/// Fallback lifetime for barriers. Normally they are removed earlier when the arena ends or Vazz dies.
/// It must outlast the longest possible arena: setup + all waves at their unscaled period + recovery (manual control
/// is not sped up by vazz_time()), plus a reserve for the escape retaliation, which pauses the waves.
#define VAZZ_ARENA_WALL_DURATION (VAZZ_ARENA_SETUP + VAZZ_ARENA_WAVES_ENRAGED * VAZZ_ARENA_WAVE_PERIOD + VAZZ_ARENA_RECOVERY + 12 SECONDS)

// Shared beam timings
#define VAZZ_FIRE_TIME (0.5 SECONDS)
/// Lifetime of the invisible beam source (longer than the longest windup + discharge).
#define VAZZ_ANCHOR_LIFETIME (6 SECONDS)

// Projectile warnings: one thin continuous line along the exact trajectory of every projectile (lasers keep their wide beams).
/// Width of the line in pixels (the soft outer band) and of its brighter core. Both must be even so that they stay centred.
#define VAZZ_BOLT_PATH_WIDTH 10
#define VAZZ_BOLT_PATH_CORE_WIDTH 4
/// Colours of the outer band and of the core (#rrggbbaa).
#define VAZZ_BOLT_PATH_COLOR "#ff2a2a55"
#define VAZZ_BOLT_PATH_CORE_COLOR "#ff6060aa"
/// A projectile that could fly fewer cells than this before an obstacle is neither shown nor fired.
#define VAZZ_BOLT_MIN_FLIGHT 3
/// How many random skull positions are compared when a fan is planned. The one where most projectiles can fly is used.
#define VAZZ_BOLT_SPOT_CANDIDATES 3

// Flight during the Shadow Bubblegum summon. The flying sprite is a state of vazz.dmi; the ascent, the hover and the
// descent are all animate() calls on a separate visual object.
#define VAZZ_FLIGHT_STATE "vazz_fly_bloody"
/// Hover height in pixels (pixel_z of the visual; Vazz himself is never lifted).
#define VAZZ_FLIGHT_HEIGHT 20
/// One half of a hover cycle. The first half is also the ascent, so Vazz is up by the end of the summon warning.
#define VAZZ_FLIGHT_STEP_TIME VAZZ_DUO_WARNING
/// Vertical drift in pixels and sideways tilt in degrees of the hover.
#define VAZZ_FLIGHT_BOB 2
#define VAZZ_FLIGHT_SWAY 3
/// One full turn of the blood circle. It fades in during the first quarter of the first turn.
#define VAZZ_FLIGHT_CIRCLE_TURN_TIME (6 SECONDS)
#define VAZZ_FLIGHT_CIRCLE_ALPHA 220
/// How long Vazz takes to come down, and the circle to fade, once the final phase is over.
#define VAZZ_FLIGHT_DESCENT_TIME (1.2 SECONDS)
#define VAZZ_LEAP_COOLDOWN (15 SECONDS)
/// Chance to choose the leap when it is available and the target is in range.
#define VAZZ_LEAP_CHANCE 35
#define VAZZ_LEAP_MIN_DISTANCE 3
#define VAZZ_LEAP_MAX_DISTANCE 10
/// The landing marker is visible for the warning and the whole flight.
#define VAZZ_LEAP_WARNING (1.6 SECONDS)
/// Time for the white orbs to reach their positions, followed by the beam-web warning.
#define VAZZ_LEAP_ORB_TRAVEL (0.6 SECONDS)
#define VAZZ_LEAP_WEB_WINDUP (0.9 SECONDS)
#define VAZZ_LEAP_TAKEOFF_TIME (0.4 SECONDS)
#define VAZZ_LEAP_ORB_RADIUS 7
#define VAZZ_LEAP_CORE_RADIUS 1
#define VAZZ_LEAP_CORE_DAMAGE 30
#define VAZZ_LEAP_WEB_DAMAGE 30
#define VAZZ_LEAP_THROW_RANGE 3
#define VAZZ_LEAP_WEB_COLOR "#65eaff"
#define VAZZ_LEAP_RECOVERY (2.0 SECONDS)
#define VAZZ_LEAP_TRAIT "vazz_leap"
/// Trait source of the temporary non-solid state during the Shadow Bubblegum flight. Separate from VAZZ_LEAP_TRAIT, so the two can never release each other.
#define VAZZ_SUMMON_TRAIT "vazz_summon"

// Final attack: Shadow Bubblegum
/// Health fraction at which the final attack becomes owed.
#define VAZZ_FINAL_HEALTH_FRACTION 0.3
/// Health Vazz restores when the duo wins.
#define VAZZ_FINAL_VICTORY_HEAL 500
/// Health restored only when every participant abandons the final encounter alive.
#define VAZZ_DUO_ESCAPE_HEAL 2000
/// Summoning: the warning (Vazz rises above a blood circle), the blood omen, the companion rising, and a short pause.
#define VAZZ_DUO_WARNING (1.6 SECONDS)
#define VAZZ_DUO_SUMMON_TIME (2 SECONDS)
#define VAZZ_DUO_RISE_TIME (1.5 SECONDS)
#define VAZZ_DUO_POSE_HOLD (1 SECONDS)
/// Keeps Vazz locked through the companion's rise and the short final pose hold.
#define VAZZ_DUO_VICTORY_LOCK_TIME (1.2 SECONDS)
/// Distance from the opponent at which the companion rises.
#define VAZZ_DUO_SUMMON_MIN_DISTANCE 3
#define VAZZ_DUO_SUMMON_MAX_DISTANCE 5
/// How often the final phase and its independent attackers are checked.
#define VAZZ_DUO_TICK 3
/// Minimum pause between Vazz's independent supporting attacks. The shadow has its own Bubblegum cooldown.
#define VAZZ_DUO_VAZZ_ATTACK_GAP (5 SECONDS)
/// Vazz blinks near Shadow Bubblegum when the two bosses become separated by more than this distance.
#define VAZZ_DUO_FOLLOW_DISTANCE 10
/// An opponent farther than this from both bosses (or no longer harmable) for VAZZ_DUO_ESCAPE_GRACE has escaped.
#define VAZZ_DUO_ESCAPE_DISTANCE 25
#define VAZZ_DUO_ESCAPE_GRACE (5 SECONDS)
/// After an interruption or a full-team retreat, the next summon is rate-limited.
#define VAZZ_DUO_RETRY_DELAY (60 SECONDS)

/// Invisible point from which beams are drawn. Keeps the beam's origin fixed even if Vazz moves.
/obj/effect/vazz_beam_anchor
	name = "vazz beam anchor"
	icon = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/// Skull blaster. Also serves as the beam source.
/// Sprite: Legion megafauna skull (96x96). Uses the same offsets as Legion itself to keep the skull centered on the tile.
/obj/effect/vazz_beam_anchor/vazz_star
	color = VAZZ_LEAP_WEB_COLOR

/obj/effect/vazz_beam_anchor/skull
	name = "череп"
	icon = 'icons/mob/lavaland/96x96megafauna.dmi'
	icon_state = "mega_legion"
	pixel_x = -32
	pixel_y = -16
	layer = LARGE_MOB_LAYER
	alpha = 0
	/// Rotation offset in degrees to make the skull face north at angle 0.
	/// Use 180 if the sprite faces south by default. If the skull faces the wrong direction, adjust this value.
	var/sprite_angle_offset = 180

/obj/effect/vazz_beam_anchor/skull/proc/appear(angle)
	var/matrix/M = new
	// Legion's original sprite is huge (and Legion itself is scaled up by another 2x), so it is heavily scaled down.
	M.Scale(VAZZ_SKULL_SCALE, VAZZ_SKULL_SCALE)
	M.Turn(angle + sprite_angle_offset)
	transform = M
	animate(src, alpha = 255, time = 3)

/obj/effect/vazz_beam_anchor/skull/proc/leave()
	animate(src, alpha = 0, pixel_y = pixel_y + 16, time = VAZZ_SKULL_LEAVE_TIME)

/// The warning line of one projectile (see vazz_draw_bolt_paths): a single translucent red strip, stretched and rotated along
/// the trajectory. The strip sprite is drawn once in code from an existing effect state (the shape is erased and replaced),
/// so no separate icon is needed. It lives exactly as long as the warning it belongs to.
/obj/effect/temp_visual/vazz_bolt_path
	name = "траектория снаряда"
	icon_state = "at_shield2"
	layer = ON_EDGED_TURF_LAYER
	duration = 5 SECONDS // fallback only; the real lifetime is passed in
	randomdir = FALSE
	/// The generated strip, shared by all lines.
	var/static/icon/line_icon

/obj/effect/temp_visual/vazz_bolt_path/Initialize(mapload, new_duration, path_angle = 0, path_length = 1)
	if(new_duration)
		duration = new_duration
	. = ..()
	if(!line_icon)
		line_icon = path_build_icon()
	icon = line_icon
	// The strip is one cell long and points north. Stretch it to the full length, turn it, then move its middle halfway
	// along the trajectory, so that one end stays at the turf the projectiles are fired from.
	var/half_length = path_length * world.icon_size / 2
	var/matrix/line = new
	line.Scale(1, path_length)
	line.Turn(path_angle)
	line.Translate(sin(path_angle) * half_length, cos(path_angle) * half_length)
	transform = line

/// Draws the strip: everything is erased first, then a soft outer band and a brighter core are painted in the middle.
/obj/effect/temp_visual/vazz_bolt_path/proc/path_build_icon()
	var/icon/strip = icon('icons/effects/effects.dmi', "at_shield2")
	strip.DrawBox(null, 1, 1, world.icon_size, world.icon_size)
	var/outer_start = world.icon_size / 2 + 1 - VAZZ_BOLT_PATH_WIDTH / 2
	strip.DrawBox(VAZZ_BOLT_PATH_COLOR, outer_start, 1, outer_start + VAZZ_BOLT_PATH_WIDTH - 1, world.icon_size)
	var/core_start = world.icon_size / 2 + 1 - VAZZ_BOLT_PATH_CORE_WIDTH / 2
	strip.DrawBox(VAZZ_BOLT_PATH_CORE_COLOR, core_start, 1, core_start + VAZZ_BOLT_PATH_CORE_WIDTH - 1, world.icon_size)
	return strip

/// The landing marker of the leap: the Drake's "certain death" marker with a lifetime set by the attack.
/obj/effect/temp_visual/dragon_swoop/vazz_landing

/obj/effect/temp_visual/dragon_swoop/vazz_landing/Initialize(mapload, new_duration)
	if(new_duration)
		duration = new_duration
	return ..()

/// Charge warning. Based on the Legionnaire's charge telegraph, but with the required duration.
/// The sprite is 96x96 and is placed on every cell of the charge path, so it is scaled down per instance (the shared
/// Legionnaire effect is not touched). The scale is applied around the sprite's centre, so it stays centred on its cell.
/obj/effect/temp_visual/dragon_swoop/legionnaire/vazz
	duration = VAZZ_CHARGE_WINDUP

/obj/effect/temp_visual/dragon_swoop/legionnaire/vazz/Initialize(mapload)
	. = ..()
	var/matrix/scaled = new
	scaled.Scale(VAZZ_CHARGE_TELEGRAPH_SCALE, VAZZ_CHARGE_TELEGRAPH_SCALE)
	transform = scaled

/// Blood spike of the charge punish window. A Vazz-specific subtype of the shared vampire spike: the shared effect is
/// not modified. It only recolours the white sprite; it deals no damage and does not stun.
/obj/effect/temp_visual/blood_spike/vazz
	color = VAZZ_BLOOD_COLOR

/// Arena barrier. Based on the existing drakewall.
/obj/effect/temp_visual/drakewall/vazz
	name = "барьер"
	desc = "Барьер из мерцающего света. Пока он стоит, выйти из круга не получится."
	duration = VAZZ_ARENA_WALL_DURATION

/// A white orb launched during Blood Leap. It is generated from a built-in effect state, so no new DMI asset is required.
/obj/effect/temp_visual/vazz_leap_orb
	name = "светящаяся сфера"
	icon_state = "at_shield2"
	duration = 5 SECONDS // the actual lifetime is passed in
	randomdir = FALSE
	light_range = 2
	var/static/icon/orb_icon

/obj/effect/temp_visual/vazz_leap_orb/Initialize(mapload, new_duration, flight_x = 0, flight_y = 0, flight_time = 0)
	if(new_duration)
		duration = new_duration
	. = ..()
	if(!orb_icon)
		orb_icon = orb_build_icon()
	icon = orb_icon
	var/matrix/orb_transform = new
	orb_transform.Scale(0.45, 0.45)
	transform = orb_transform
	alpha = 0
	animate(src, alpha = 255, pixel_x = flight_x, pixel_y = flight_y, time = max(flight_time, 1))

/obj/effect/temp_visual/vazz_leap_orb/proc/orb_build_icon()
	var/icon/orb = icon('icons/effects/effects.dmi', "at_shield2")
	orb.DrawBox(null, 1, 1, world.icon_size, world.icon_size)
	var/center = round(world.icon_size / 2)
	var/static/list/outer_widths = list(4, 8, 10, 12, 14, 14, 12, 10, 8, 4)
	for(var/i in 1 to length(outer_widths))
		var/width = outer_widths[i]
		var/y = center - round(length(outer_widths) / 2) + i - 1
		orb.DrawBox("#ffffff70", center - round(width / 2), y, center + round(width / 2), y)
	var/static/list/core_widths = list(4, 6, 8, 8, 6, 4)
	for(var/i in 1 to length(core_widths))
		var/width = core_widths[i]
		var/y = center - 3 + i - 1
		orb.DrawBox("#ffffffff", center - round(width / 2), y, center + round(width / 2), y)
	return orb

/** Vazz projectile. Slow enough to be dodged. */
/obj/projectile/vazz_bolt
	name = "призрачный снаряд"
	icon_state = "chronobolt"
	damage = VAZZ_BOLT_DAMAGE
	speed = 3.5
	var/obj/item/gun/fired_from

/obj/projectile/vazz_bolt/get_ru_names()
	return alist(
		NOMINATIVE = "призрачный снаряд",
		GENITIVE = "призрачного снаряда",
		DATIVE = "призрачному снаряду",
		ACCUSATIVE = "призрачный снаряд",
		INSTRUMENTAL = "призрачным снарядом",
		PREPOSITIONAL = "призрачном снаряде",
	)

/// Visual effect for body evacuation. Purely cosmetic: it is not a portal, and nothing can pass through it.
/obj/effect/temp_visual/vazz_evac
	icon_state = "bhole3"
	duration = 2 SECONDS

/// Body segment left behind by a hound: a fading trail that makes the winding path readable. Purely visual (it deals no damage).
/// It is the Hierophant's "squares" sprite, full-tile and tinted bright red, dimmer than the hound itself.
/obj/effect/temp_visual/vazz_hound_segment
	name = "Зараженный рой преследователей"
	icon_state = "hierophant_squares_indefinite"
	color = VAZZ_HOUND_COLOR
	layer = BELOW_MOB_LAYER
	duration = VAZZ_HOUND_TAIL_TIME
	randomdir = FALSE

/obj/effect/temp_visual/vazz_hound_segment/Initialize(mapload)
	. = ..()
	var/matrix/end_matrix = new
	end_matrix.Scale(0.7, 0.7)
	alpha = 150
	animate(src, alpha = 0, transform = end_matrix, time = VAZZ_HOUND_TAIL_TIME)

/// The danger zone of a lunge: one full-tile marker on every cell around the hound (the 3x3 area), shown for the whole lunge.
/// A target standing on any of them when the lunge ends is hit; this is exactly the get_dist() <= 1 check of the hit.
/obj/effect/temp_visual/vazz_hound_strike
	name = "Зараженный рой преследователей"
	desc = "Уйдите с пути!"
	icon_state = "hierophant_blast_indefinite"
	color = VAZZ_HOUND_COLOR
	layer = BELOW_MOB_LAYER
	duration = VAZZ_HOUND_LUNGE_TIME
	randomdir = FALSE

/obj/effect/temp_visual/vazz_hound_strike/Initialize(mapload)
	. = ..()
	alpha = 200

/**
 * A infected swarm of hounds summoned by Vazz (see vazz_hounds_attack).
 *
 * Behavioural reference: the Hierophant's chaser (it steps, periodically re-reads its target's position and re-aims), but
 * it is guided rather than a tile-by-tile chase:
 * - it keeps a heading and can only turn by VAZZ_HOUND_TURN_RATE degrees per re-aim (every VAZZ_HOUND_RECALC_STEPS steps);
 * - between re-aims the path swings around the heading (a sine wobble), which gives the snake-like windings;
 * - it keeps the single target it was created with for its whole life and never reassigns it;
 * - it deals damage once, through a lunge with a visible wind-up (a red 3x3 danger zone around it), and then disappears.
 *   A target that steps out of the zone during the lunge is missed (at most VAZZ_HOUND_MAX_LUNGES lunges per infected swarm of hounds);
 * - it vanishes when it expires, leaves its range, is blocked for good, circles without progress, loses a valid target,
 *   the arena shield goes up, or Vazz dies. Vazz also removes every hound himself (vazz_clear_hounds).
 * Visuals follow the Hierophant: the bright full-tile blast sprite, tinted red, with a glow, instead of a small dim marker.
 * The hound is not rotated: like the Hierophant's blasts it stays aligned to the tile grid.
 */
/obj/effect/temp_visual/vazz_hound
	name = "Зараженный рой преследователей"
	desc = "Напоминающий искаженную версию атаки Иерофанта."
	icon_state = "hierophant_blast_indefinite"
	color = VAZZ_HOUND_COLOR
	light_range = VAZZ_HOUND_LIGHT_RANGE
	light_power = VAZZ_HOUND_LIGHT_POWER
	light_color = VAZZ_HOUND_COLOR
	layer = BELOW_MOB_LAYER
	duration = VAZZ_HOUND_DURATION
	randomdir = FALSE
	var/mob/living/simple_animal/hostile/megafauna/vazz/hound_owner
	/// The one target of this infected swarm of hounds.
	var/mob/living/hound_target
	var/hound_damage = VAZZ_HOUND_DAMAGE
	/// Deciseconds between two steps.
	var/step_time = VAZZ_HOUND_STEP_TIME
	var/turf/spawn_turf
	/// Direction of travel in degrees (0 = north, clockwise).
	var/heading = 0
	var/wind_phase = 0
	var/steps_taken = 0
	/// Closest distance to the target so far, steps since it last improved and number of stalls so far.
	var/best_dist = INFINITY
	var/stall_steps = 0
	var/stalls = 0
	/// Steps left in which the infected swarm of hounds heads straight for the target (loop protection).
	var/focus_steps = 0
	var/blocked_steps = 0
	var/lunges_missed = 0
	var/lunging = FALSE
	/// The infected swarm of hounds is already disappearing: no more ticks.
	var/retiring = FALSE
	var/list/recent_turfs = list()

/obj/effect/temp_visual/vazz_hound/Initialize(mapload, mob/living/simple_animal/hostile/megafauna/vazz/new_owner, mob/living/new_target, new_step_time, new_damage)
	. = ..()
	if(QDELETED(new_owner) || QDELETED(new_target))
		return INITIALIZE_HINT_QDEL
	hound_owner = new_owner
	hound_target = new_target
	if(new_step_time)
		step_time = new_step_time
	if(new_damage)
		hound_damage = new_damage
	spawn_turf = get_turf(src)
	hound_owner.active_hounds += src
	wind_phase = rand(0, 359)
	var/turf/prey_turf = get_turf(hound_target)
	if(spawn_turf && prey_turf)
		heading = get_angle(spawn_turf, prey_turf)
	// The warning: the infected swarm of hounds rises out of the ground and lies still for VAZZ_HOUND_EMERGE_TIME.
	alpha = 40
	transform = hound_matrix(0.3)
	animate(src, alpha = 255, transform = hound_matrix(1), time = VAZZ_HOUND_EMERGE_TIME)
	new /obj/effect/temp_visual/small_smoke/halfsecond(spawn_turf)
	playsound(src, 'sound/misc/demon_attack1.ogg', 40, TRUE, -1)
	addtimer(CALLBACK(src, PROC_REF(hound_tick)), VAZZ_HOUND_EMERGE_TIME)

/obj/effect/temp_visual/vazz_hound/Destroy()
	if(hound_owner)
		hound_owner.active_hounds -= src
	hound_owner = null
	hound_target = null
	spawn_turf = null
	recent_turfs.Cut()
	return ..()

/// Only scales: the sprites are tile-aligned squares, a rotated square would spill over the neighbouring cells as a diamond.
/obj/effect/temp_visual/vazz_hound/proc/hound_matrix(scale)
	var/matrix/result = new
	result.Scale(scale, scale)
	return result

/// The infected swarm of hounds may keep hunting: Vazz is alive, the arena shield is down, and the target is still a valid, living target on this level.
/obj/effect/temp_visual/vazz_hound/proc/hound_valid()
	if(QDELETED(hound_owner) || hound_owner.stat == DEAD || world.time < hound_owner.arena_shield_until)
		return FALSE
	if(QDELETED(hound_target) || hound_target.stat == DEAD || !hound_owner.vazz_target_ok(hound_target))
		return FALSE
	var/turf/here = get_turf(src)
	var/turf/prey_turf = get_turf(hound_target)
	return here && prey_turf && here.z == prey_turf.z

/// Fades the infected swarm of hounds out and removes it. Safe to call repeatedly.
/obj/effect/temp_visual/vazz_hound/proc/hound_vanish()
	if(retiring)
		return
	retiring = TRUE
	animate(src, alpha = 0, time = 3)
	addtimer(CALLBACK(src, PROC_REF(hound_remove)), 3)

/obj/effect/temp_visual/vazz_hound/proc/hound_remove()
	if(!QDELETED(src))
		qdel(src)

/// A cell the infected swarm of hounds can crawl onto: open ground without lava, chasms or obstacles (mobs do not block it).
/obj/effect/temp_visual/vazz_hound/proc/hound_can_enter(turf/destination, turf/origin)
	if(!destination || destination.density || islava(destination) || ischasm(destination) || destination.is_blocked_turf(exclude_mobs = TRUE))
		return FALSE
	// No squeezing diagonally between two solid corners.
	var/step_x = destination.x - origin.x
	var/step_y = destination.y - origin.y
	if(step_x && step_y)
		var/turf/corner_a = locate(origin.x + step_x, origin.y, origin.z)
		var/turf/corner_b = locate(origin.x, origin.y + step_y, origin.z)
		if(corner_a && corner_b && corner_a.density && corner_b.density)
			return FALSE
	return TRUE

/// The neighbouring cell lying in the given direction (degrees, 0 = north, clockwise); one of the eight directions.
/obj/effect/temp_visual/vazz_hound/proc/hound_turf_at_angle(turf/origin, angle)
	var/sine = sin(angle)
	var/cosine = cos(angle)
	var/step_x = 0
	var/step_y = 0
	if(abs(sine) > 0.38)
		step_x = (sine > 0) ? 1 : -1
	if(abs(cosine) > 0.38)
		step_y = (cosine > 0) ? 1 : -1
	return locate(origin.x + step_x, origin.y + step_y, origin.z)

/// One tick: lunge if the target is within reach, otherwise take one winding step. Every path ends in another timer or in hound_vanish().
/obj/effect/temp_visual/vazz_hound/proc/hound_tick()
	if(QDELETED(src) || retiring || lunging)
		return
	var/turf/here = get_turf(src)
	if(!here || !hound_valid() || steps_taken >= VAZZ_HOUND_MAX_STEPS || get_dist(here, spawn_turf) > VAZZ_HOUND_MAX_RANGE)
		hound_vanish()
		return
	var/turf/prey_turf = get_turf(hound_target)
	var/prey_dist = get_dist(here, prey_turf)
	if(prey_dist <= 1)
		hound_lunge(here, prey_turf)
		return
	hound_step(here, prey_turf, prey_dist)
	if(retiring)
		return
	addtimer(CALLBACK(src, PROC_REF(hound_tick)), step_time)

/// One step of the hunt: periodic imperfect re-aim, winding, then the first free cell among the candidate directions.
/obj/effect/temp_visual/vazz_hound/proc/hound_step(turf/here, turf/prey_turf, prey_dist)
	steps_taken++
	// Re-aim: only every few steps, and never by more than the turn rate (unless the loop protection has kicked in).
	if(focus_steps > 0 || (steps_taken % VAZZ_HOUND_RECALC_STEPS) == 1)
		var/delta = get_angle(here, prey_turf) - heading
		while(delta > 180)
			delta -= 360
		while(delta < -180)
			delta += 360
		var/turn_limit = (focus_steps > 0) ? 180 : VAZZ_HOUND_TURN_RATE
		heading += clamp(delta, -turn_limit, turn_limit)
		while(heading >= 360)
			heading -= 360
		while(heading < 0)
			heading += 360
	// Winding: the swing shrinks near the target, so the infected swarm of hounds does not circle around it.
	var/wobble = 0
	if(focus_steps > 0)
		focus_steps--
	else
		wind_phase += VAZZ_HOUND_WIND_SPEED
		wobble = sin(wind_phase) * VAZZ_HOUND_WIND_AMPLITUDE * clamp(prey_dist / 6, 0.25, 1)
	var/step_angle = heading + wobble
	// Loop protection.
	if(prey_dist < best_dist)
		best_dist = prey_dist
		stall_steps = 0
	else
		stall_steps++
		if(stall_steps >= VAZZ_HOUND_STALL_STEPS)
			stall_steps = 0
			stalls++
			focus_steps = VAZZ_HOUND_FOCUS_STEPS
			if(stalls > VAZZ_HOUND_MAX_STALLS)
				hound_vanish()
				return
	// The wanted direction first, then gentle and sharp detours. Cells visited a moment ago are only used as a last resort.
	var/turf/chosen
	var/turf/fallback
	var/static/list/step_offsets = list(0, 45, -45, 90, -90)
	for(var/offset in step_offsets)
		var/turf/candidate = hound_turf_at_angle(here, step_angle + offset)
		if(!hound_can_enter(candidate, here))
			continue
		if(!fallback)
			fallback = candidate
		if(!(candidate in recent_turfs))
			chosen = candidate
			break
	if(!chosen)
		chosen = fallback
	if(!chosen)
		blocked_steps++
		if(blocked_steps >= VAZZ_HOUND_MAX_BLOCKED)
			hound_vanish()
		return
	blocked_steps = 0
	new /obj/effect/temp_visual/vazz_hound_segment(here)
	var/old_x = here.x
	var/old_y = here.y
	forceMove(chosen)
	recent_turfs += chosen
	if(length(recent_turfs) > 4)
		recent_turfs.Cut(1, 2)
	// Glide from the previous cell instead of jumping.
	pixel_x = (old_x - chosen.x) * world.icon_size
	pixel_y = (old_y - chosen.y) * world.icon_size
	animate(src, pixel_x = 0, pixel_y = 0, transform = hound_matrix(1), time = step_time)

/// The target is within one tile: rear up (the warning), then strike.
/obj/effect/temp_visual/vazz_hound/proc/hound_lunge(turf/here, turf/prey_turf)
	lunging = TRUE
	var/lunge_x = clamp(prey_turf.x - here.x, -1, 1)
	var/lunge_y = clamp(prey_turf.y - here.y, -1, 1)
	// The danger zone: every cell the lunge can reach, i.e. the 3x3 area around the hound.
	for(var/turf/strike_turf in RANGE_TURFS(1, here))
		if(strike_turf == here || strike_turf.density)
			continue
		new /obj/effect/temp_visual/vazz_hound_strike(strike_turf)
	animate(src, pixel_x = lunge_x * 12, pixel_y = lunge_y * 12, transform = hound_matrix(1.2), time = VAZZ_HOUND_LUNGE_TIME)
	playsound(src, 'sound/weapons/punchmiss.ogg', 50, TRUE, -1)
	addtimer(CALLBACK(src, PROC_REF(hound_lunge_resolve)), VAZZ_HOUND_LUNGE_TIME)

/// End of the lunge: a hit if the target is still within one tile, otherwise a miss (the infected swarm of hounds recovers and keeps hunting a limited number of times).
/obj/effect/temp_visual/vazz_hound/proc/hound_lunge_resolve()
	if(QDELETED(src) || retiring)
		return
	lunging = FALSE
	var/turf/here = get_turf(src)
	if(!here || !hound_valid())
		hound_vanish()
		return
	if(get_dist(here, get_turf(hound_target)) <= 1)
		// A single hit; the infected swarm of hounds is gone afterwards, so the same player is never hit twice by it.
		var/list/already_hit = list()
		if(hound_owner.vazz_hit(hound_target, hound_damage, BRUTE, already_hit, "Зараженный рой преследователей [hound_owner.declent_ru(GENITIVE)] впивается в вас!"))
			playsound(here, 'sound/weapons/rapierhit.ogg', 80, TRUE, -1)
			new /obj/effect/temp_visual/small_smoke/halfsecond(here)
		hound_vanish()
		return
	lunges_missed++
	if(lunges_missed >= VAZZ_HOUND_MAX_LUNGES)
		hound_vanish()
		return
	animate(src, pixel_x = 0, pixel_y = 0, transform = hound_matrix(1), time = 2)
	addtimer(CALLBACK(src, PROC_REF(hound_tick)), step_time)

/// Vazz's destabilizer: the standard crusher projectile, but with the following modifications:
/// — Targets are filtered on impact (players, allied and tameable fauna, and all megafauna are passed through).
/// — The standard destabilizer deals no damage (damage = 0, nodamage: it only applies a mark), so damage to already
///   marked ordinary fauna is added locally here.
/// — The owner is notified of the shot's outcome (hit/disappeared), which patrol uses to determine whether the attempt succeeded.
/obj/projectile/destabilizer/vazz
	var/mob/living/simple_animal/hostile/megafauna/vazz/vazz_owner
	var/vazz_shot_id = 0
	var/vazz_reported = FALSE

/obj/projectile/destabilizer/vazz/Destroy()
	vazz_report(FALSE)
	vazz_owner = null
	return ..()

/obj/projectile/destabilizer/vazz/proc/vazz_report(hit)
	if(vazz_reported)
		return
	vazz_reported = TRUE
	if(vazz_owner && !QDELETED(vazz_owner))
		vazz_owner.vazz_crusher_shot_resolved(vazz_shot_id, hit)

/obj/projectile/destabilizer/vazz/on_hit(atom/target, blocked = FALSE)
	if(isliving(target))
		var/mob/living/victim = target
		if(!vazz_owner || QDELETED(vazz_owner) || !vazz_owner.client || !vazz_owner.vazz_valid_prey(victim))
			forcedodge = 1 // The AI never shoots living targets; players, allies, and megafauna receive neither marks nor damage, and the projectile continues onward.
			return
		var/had_mark = victim.has_status_effect(STATUS_EFFECT_CRUSHERMARK)
		. = ..() // Applies the standard crusher mark.
		if(had_mark)
			victim.adjustBruteLoss(VAZZ_CRUSHER_MARKED_DAMAGE)
		vazz_report(TRUE)
		return .
	. = ..()
	vazz_report(TRUE)
	return .

/// Vazz's projectile flies through whatever he may not harm (allies, his companion, neutral Kidans). This is decided before
/// the hit: bullet_act() applies the damage before on_hit() is called.
/obj/projectile/vazz_bolt/iff_passes_through(atom/bumped_atom)
	var/mob/living/simple_animal/hostile/megafauna/vazz/owner = firer
	if(isliving(bumped_atom) && istype(owner) && !owner.vazz_can_harm(bumped_atom))
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/megafauna/vazz
	name = "Vazz"
	desc = "Одинокая фигура в личной броне. Кем он был и чем стал — неизвестно."
	health = 5000
	maxHealth = 5000
	icon_state = "vazz_bloody"
	icon_living = "vazz_bloody"
	icon = 'icons/mob/lavaland/vazz.dmi'
	enraged = FALSE
	crusher_loot = list(/obj/structure/closet/crate/necropolis/vazz/crusher)
	loot = list(/obj/structure/closet/crate/necropolis/vazz)
	enraged_loot = /obj/item/disk/fauna_research/vazz
	enraged_unique_loot = /obj/item/crusher_trophy/unstable_redspace_crystal
	light_color = "#A5603A"
	speak_emote = list("говорит")
	tts_seed = "Wrathion_Deathwing"
	speed = 3
	melee_damage_lower = 28
	melee_damage_upper = 32
	rapid_melee = 2 // Number of attacks per AI attack cycle. Previously, Vazz only performed one attack, making him barely fight in melee.
	ranged = TRUE
	var/obj/item/gps/internal/vazz/internal_gps
	del_on_death = TRUE
	deathmessage = "Падает на землю и растворяется в крови"
	death_sound = 'sound/voice/kidan/deathgasp1.ogg'
	footstep_type = FOOTSTEP_MOB_HEAVY
	achievement_type = /datum/award/achievement/boss/vazz_kill
	crusher_achievement_type = /datum/award/achievement/boss/vazz_crusher
	score_achievement_type = /datum/award/score/vazz_score
	attack_action_types = list(
		/datum/action/innate/megafauna_attack/vazz_charge,
		/datum/action/innate/megafauna_attack/vazz_cross,
		/datum/action/innate/megafauna_attack/vazz_shot,
		/datum/action/innate/megafauna_attack/vazz_blasters,
		/datum/action/innate/megafauna_attack/vazz_arena,
		/datum/action/innate/megafauna_attack/vazz_crusher,
		/datum/action/innate/megafauna_attack/vazz_hounds,
		/datum/action/innate/megafauna_attack/vazz_blood_leap,
	)
	// Attack order in the main cycle.
	var/static/list/attack_sequence = list(VAZZ_ATTACK_CHARGE, VAZZ_ATTACK_BLASTERS, VAZZ_ATTACK_HOUNDS, VAZZ_ATTACK_CROSS, VAZZ_ATTACK_SHOT)
	/// Index of the next attack in attack_sequence.
	var/combo_step = 1
	/// Number of consecutive melee attacks Vazz has attempted.
	var/melee_streak = 0
	/// Until when Vazz is busy attacking. Expires automatically, preventing him from getting stuck indefinitely.
	var/busy_until = 0
	/// Until when the melee window remains active.
	var/melee_until = 0
	/// When Vazz can next swat players standing at point-blank range.
	var/next_swat_at = 0
	/// When charge can next be used to close the gap.
	var/charge_ready_at = 0
	/// When the arena can next be activated.
	var/arena_ready_at = 0
	/// TRUE from takeoff until landing (or until the leap is aborted). Vazz is invisible and non-solid meanwhile.
	var/leaping = FALSE
	/// Incremented when a leap starts and when it is aborted, so that a leap that was cut short cannot continue.
	var/leap_token = 0
	var/leap_ready_at = 0
	var/leap_saved_alpha = 255
	var/leap_saved_mouse_opacity = MOUSE_OPACITY_OPAQUE
	/// Landing marker, danger lines and safe tiles of the current leap.
	var/list/leap_effects = list()
	/// Until when Vazz is invulnerable (arena shield). Expires automatically.
	var/arena_shield_until = 0
	/// Arena shield overlay.
	var/mutable_appearance/arena_shield_overlay
	/// Infected swarm of hounds hounds currently alive (see vazz_hounds_attack). Removed on death and deletion.
	var/list/active_hounds = list()
	/// Barriers belonging to the current arena.
	var/list/arena_walls = list()
	/// Living players who were inside the arena when its preparation ended. Only they can trigger the escape retaliation.
	var/list/arena_participants = list()
	/// The escape retaliation has already happened in this arena.
	var/arena_escape_used = FALSE
	/// A retaliation rage is in effect (temporary colour, light and speed); the saved speed is restored afterwards.
	var/escape_rage_active = FALSE
	var/escape_saved_move_delay = 0
	/// Until when swat remains active (see VAZZ_SWAT_DURING_RECOVERY).
	var/swat_until = 0
	/// Until when swat is suppressed regardless of swat_until (the punish window after a complete charge series).
	var/swat_suppressed_until = 0
	/// Until when Vazz stands still after a complete charge series (see vazz_charge_punish_window).
	var/charge_punish_until = 0
	/// The arena has already been used: Vazz has entered phase two.
	var/phase_two = FALSE
	/// Until when the attack pose remains active (see vazz_pose).
	var/pose_until = 0
	/// TRUE from the start of the Shadow Bubblegum flight until Vazz has landed again. The mob itself is hidden and not solid meanwhile; the visuals below are what is seen.
	var/summon_animation_active = FALSE
	/// TRUE while Vazz is coming down. Only an instant end can still cut that short.
	var/summon_landing = FALSE
	/// Identifies the running flight, so a landing timer of an earlier flight does nothing.
	var/summon_flight_serial = 0
	/// Vazz's flying double (vazz_fly_bloody) and the blood circle under him. Vazz's own icon, tile and health bar are never touched.
	var/obj/effect/vazz_flight/summon_flight_visual
	var/obj/effect/vazz_flight_circle/summon_flight_circle
	/// Vazz's original alpha, restored when he lands.
	var/summon_saved_alpha = 255
	/// Have we used our final attack yet? Spent only when the final phase is won or the companion is destroyed.
	var/final_available = TRUE
	/// The final attack is owed: set once health drops to VAZZ_FINAL_HEALTH_FRACTION. It survives healing and interruptions.
	var/final_pending = FALSE
	/// TRUE from the start of the summoning until the final phase ends. Blocks a second summon.
	var/final_active = FALSE
	/// Advanced when a final phase starts and ends, so that sleeping steps from before cannot continue.
	var/final_serial = 0
	/// Players who were present when the final phase began (UID -> weakref).
	var/list/final_participants = list()
	/// Participants who have escaped this specific attempt (UID -> TRUE).
	var/list/final_phase_escapees = list()
	/// Participants who died or entered critical condition (UID -> TRUE).
	var/list/final_participant_defeated = list()
	/// Per-participant grace timers for leaving the battlefield (UID -> world.time).
	var/list/final_out_of_reach_since = list()
	/// Players who left a final phase through a jaunter (UID -> TRUE). Vazz greets them differently on a later attempt.
	var/list/final_escapees = list()
	/// The companion; null outside the final phase and before it has risen.
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/final_companion
	var/final_companion_awake = FALSE
	/// Weak references to the beam anchors, skulls and projectiles made during the final phase, removed when it ends.
	var/list/final_effects = list()
	/// Independent supporting-attack rotation; Bubblegum is not tied to this timer.
	var/final_step = 1
	var/final_next_vazz_attack_at = 0
	var/final_retry_at = 0
	/// Whether this Vazz has already started the supermassive ash storm. Set together with the call, so the storm is requested only once.
	var/reward_storm_started = FALSE
	/// Station pacifism, editable at runtime through View Variables. TRUE: on the station Vazz is peaceful and only retaliates against mobs that attacked him (see vazz_can_harm). FALSE: on the station he behaves like an ordinary hostile megafauna. It is read on every check, so a change takes effect immediately. It has no effect off the station.
	var/station_pacifism = TRUE
	/// Patrol is enabled.
	var/patrol_enabled = TRUE
	/// Spawn location: patrol routes are built around this point.
	var/turf/patrol_home
	/// Vazz's current destination (route waypoint, last known target position, or player in hard mode).
	var/turf/patrol_destination
	var/turf/patrol_last_pos
	var/patrol_stuck = 0
	/// Exploration: visited areas (cell key -> last visit time), recently selected areas, and last heading.
	var/list/explore_visited = list()
	var/list/explore_recent = list()
	var/explore_heading = 0
	/// Navigation: current path (list of turfs, starting from the current position), its destination, replanning time, and stuck events.
	var/list/nav_path
	var/turf/nav_goal
	/// Area Vazz is leaving; null when not in return mode.
	var/area/nav_escape_origin_area
	/// State of the incremental escape search. Processes a limited number of tiles per tick.
	var/nav_escape_search_active = FALSE
	var/turf/nav_escape_search_start
	var/list/nav_escape_search_costs
	var/list/nav_escape_search_parents
	var/list/nav_escape_search_buckets
	var/nav_escape_search_current_cost = 0
	var/nav_escape_retry_at = 0
	var/nav_plan_status = VAZZ_PLAN_FOUND
	/// Number of A* nodes already processed during this patrol tick (budget: VAZZ_NAV_TICK_BUDGET).
	var/nav_plan_nodes_used = 0
	/// Timer of the next patrol tick.
	var/patrol_timer
	/// Suspended A* search, continued on a later tick.
	var/datum/vazz_nav_search/nav_search
	/// Next time a safe cell is looked for while Vazz is on lava.
	var/lava_recovery_at = 0
	/// Vazz is considered trapped in an isolated area; no search is repeated until this time.
	var/nav_isolated_until = 0
	var/nav_isolated_count = 0
	/// After a failed emergency tunneling attempt, another attempt cannot start until this time.
	var/nav_fallback_cooldown_until = 0
	/// Overall escape budget: does not reset when replanning after each destroyed rock.
	var/nav_escape_session_started_at = 0
	var/nav_escape_dig_count = 0
	var/nav_escape_no_route_count = 0
	var/nav_escape_abandoned = FALSE
	var/nav_adjacent_goal = FALSE
	var/nav_goal_since = 0
	var/nav_replan_at = 0
	var/nav_stuck_events = 0
	/// Start time of emergency direct tunneling and the rock tiles already selected.
	var/nav_fallback_started_at = 0
	var/list/nav_fallback_rock_keys = list()
	/// Tiles Vazz failed to enter (tile -> blocked until) and unreachable destinations (key -> blocked until).
	var/list/nav_blocked = list()
	var/list/nav_bad_goals = list()
	var/combat_stuck = 0
	/// Briefly suspends patrol/tasks if the hostile AI drops a combat target.
	var/combat_resume_until = 0
	var/explore_fails = 0
	/// Dead players Vazz intends to rescue (normal mode only): UID -> weak reference.
	var/list/rescue_queue = list()
	var/patrol_pause_until = 0
	/// Current task (a VAZZ_TASK_* constant) and its weakly referenced target. vazz_task_clear() resets them to VAZZ_TASK_IDLE when the patrol tick finds the target invalid or the task timed out; Destroy() also nulls the target.
	var/current_task = VAZZ_TASK_IDLE
	var/datum/weakref/current_task_target
	var/current_task_until = 0
	var/next_task_scan = 0
	var/next_rescue_body_scan = 0
	/// Until when Vazz is busy with the crusher or feeding (patrol does not move him during this time).
	var/task_busy_until = 0
	/// Shared destabilizer shot cooldown (manual mode and AI).
	var/crusher_shot_ready_at = 0
	var/crusher_shot_id = 0
	/// Result of the last shot: null — still in flight, TRUE — hit, FALSE — disappeared without hitting.
	var/crusher_shot_result
	/// Number of shots fired at each rock (key "x:y:z") and rocks that could not be broken.
	var/list/crusher_rock_attempts = list()
	var/list/crusher_failed_rocks = list()
	var/feed_ready_at = 0
	/// Amount of health already restored through feeding.
	var/feed_total = 0
	/// Anti-farming protection: feeding site tile key -> when it can be used for healing again.
	var/list/feed_sites = list()
	/// Neutrality toward Kidans: UIDs of Kidans who attacked Vazz first or triggered hard mode.
	var/list/provoked_kidans = list()
	/// Everyone who attacked Vazz: UID -> until when he remembers the attacker. Only these targets can be pursued beyond his territory.
	var/list/attackers = list()
	/// Combat initiator (the first attacker, until the previous initiator dies or is forgotten).
	var/mob/living/combat_initiator
	/// Target rotation: UID -> when this player was last selected for a targeted attack.
	var/list/last_targeted = list()
	/// Target marks: UID -> list(mob, overlay), and when the warning was last sent.
	var/list/target_marks = list()
	var/list/mark_message_until = list()
	/// Arena serial number: delayed lightning from a previous arena cannot trigger during a new one.
	var/arena_serial = 0
	var/list/thunder_telegraphs = list()
	/// Living player mobs whose deaths are monitored (UID -> weak reference; a client may move to a ghost after death).
	wander = FALSE
	var/list/watched_players = list()
	/// Whose death has already been announced (to prevent repeating the line).
	var/gib_quip_uid
	var/list/gib_lines = list("Again…", "Again, runt…", "Next, runt")
	/// Bodies whose deaths have already been processed (shared list: multiple Vazz instances must not process the same death twice).
	var/static/list/handled_deaths = list()
	var/list/quiet_lines = list(
		"...Никто не вечен.",
		"...Всё это я уже видел.",
		"...Перед лицом смерти все равны.",
		"...Как ты думаешь, достаточно ли ты силён, чтобы защитить слабых?",
		"...Не торопись, здесь нет главного героя, и не всё зависит от нас.",
		"...Лаваленд, прекрасное место знаешь ли...",
	)

/obj/item/gps/internal/vazz
	icon_state = null
	gpstag = "Vazzek Zrakc Signal"
	desc = "Вы не можете понять, почему сигнал искажён.."
	/// The actual tag that occasionally emerges through the interference.
	var/true_tag = "Vazzek Zrakc Signal"
	/// Interference symbols.
	var/static/list/glitch_glyphs = list("Ѱ", "Ж", "Ψ", "Ξ", "Ω", "Σ", "Ѫ", "Ҩ", "Ʒ", "Ŧ", "Ǯ", "Ϟ", "¤", "§")

/obj/item/gps/internal/vazz/Initialize(mapload)
	. = ..()
	// The parent adds the tag to name, which ghosts can see through orbit.
	name = "Искажённый сигнал"
	START_PROCESSING(SSobj, src)

/obj/item/gps/internal/vazz/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/gps/internal/vazz/process(seconds_per_tick)
	if(prob(10))
		gpstag = true_tag
		return
	var/new_tag = ""
	for(var/i in 1 to rand(5, 7))
		new_tag += pick(glitch_glyphs)
	new_tag += " "
	for(var/i in 1 to rand(4, 6))
		new_tag += pick(glitch_glyphs)
	gpstag = new_tag

/mob/living/simple_animal/hostile/megafauna/vazz/get_ru_names()
	return alist(
		NOMINATIVE = "Вазз",
		GENITIVE = "Вазза",
		DATIVE = "Ваззу",
		ACCUSATIVE = "Вазза",
		INSTRUMENTAL = "Ваззом",
		PREPOSITIONAL = "Ваззе",
	)

/mob/living/simple_animal/hostile/megafauna/vazz/Initialize(mapload)
	. = ..()
	if(true_spawn)
		for(var/mob/living/simple_animal/hostile/megafauna/vazz/B in GLOB.alive_mob_list)
			if(B != src)
				return INITIALIZE_HINT_QDEL // There can be only one
	internal_gps = new /obj/item/gps/internal/vazz(src)
	ADD_TRAIT(src, TRAIT_NO_FLOATING_ANIM, INNATE_TRAIT)
	AddElement(/datum/element/simple_flying)
	AddComponent(/datum/component/boss_music, 'sound/music/boss/boundless_boss.ogg', COMSIG_HOSTILE_FOUND_TARGET)
	addtimer(CALLBACK(src, PROC_REF(vazz_guard_tick)), 2)
	patrol_home = get_turf(src)
	if(patrol_enabled)
		patrol_timer = addtimer(CALLBACK(src, PROC_REF(vazz_patrol_tick)), VAZZ_PATROL_TICK, TIMER_STOPPABLE)
	addtimer(CALLBACK(src, PROC_REF(vazz_death_watch_tick)), VAZZ_DEATH_WATCH_IDLE_TICK)

/mob/living/simple_animal/hostile/megafauna/vazz/Destroy()
	vazz_duo_cleanup(TRUE)
	vazz_summon_animation_end(TRUE)
	vazz_leap_abort()
	vazz_clear_arena()
	vazz_clear_hounds()
	vazz_shield_off()
	vazz_clear_marks()
	if(internal_gps)
		qdel(internal_gps)
		internal_gps = null
	// Timers (guard, patrol, death monitoring, lightning, evacuation) are stopped by the QDELETED check.
	// We only release references here. Lists are cleared rather than nulled: projectiles still in flight may query the target filter.
	watched_players.Cut()
	thunder_telegraphs.Cut()
	target_marks.Cut()
	patrol_enabled = FALSE
	patrol_home = null
	patrol_destination = null
	patrol_last_pos = null
	nav_path = null
	nav_goal = null
	nav_escape_search_active = FALSE
	nav_escape_search_start = null
	nav_escape_search_costs = null
	nav_escape_search_parents = null
	nav_escape_search_buckets = null
	nav_escape_origin_area = null
	nav_escape_session_started_at = 0
	nav_escape_dig_count = 0
	nav_escape_no_route_count = 0
	nav_escape_abandoned = FALSE
	nav_fallback_started_at = 0
	nav_fallback_rock_keys.Cut()
	nav_search = null
	combat_initiator = null
	current_task_target = null
	// Release unfinished rescue claims so another Vazz instance can discover them.
	for(var/uid in rescue_queue)
		handled_deaths -= uid
	rescue_queue.Cut()
	crusher_rock_attempts = null
	crusher_failed_rocks = null
	feed_sites = null
	return ..()

/mob/living/simple_animal/hostile/megafauna/vazz/death(gibbed)
	vazz_duo_cleanup(TRUE)
	vazz_summon_animation_end(TRUE)
	vazz_leap_abort()
	vazz_clear_arena()
	vazz_clear_hounds()
	vazz_shield_off()
	vazz_clear_marks()
	watched_players.Cut()
	new /obj/effect/temp_visual/dir_setting/vazz(get_turf(src), dir)
	return ..()

/**
 * Starts the supermassive ash storm once the boss reward chest has really been created.
 *
 * The trigger is the chest, not death(): drop_loot() is reached only after a successful death, and the turf is checked
 * afterwards for a new Vazz chest (the regular one or its crusher variant, which replaces it on a crusher kill). Hardmode
 * disks and the other loot do not count. The Z-level is taken from the drop turf before Vazz is deleted (del_on_death),
 * and the weather is started through INVOKE_ASYNC so that src is not used afterwards and its setup cannot stall the death.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/drop_loot()
	var/turf/loot_turf = get_turf(drop_location())
	var/list/old_chests = list()
	for(var/obj/structure/closet/crate/necropolis/vazz/chest in loot_turf)
		old_chests += chest
	. = ..()
	if(reward_storm_started || !loot_turf)
		return
	for(var/obj/structure/closet/crate/necropolis/vazz/chest in loot_turf)
		if(chest in old_chests)
			continue
		reward_storm_started = TRUE
		INVOKE_ASYNC(SSweather, TYPE_PROC_REF(/datum/controller/subsystem/weather, run_weather), /datum/weather/ash_storm/supermassive, loot_turf.z)
		return

/obj/effect/temp_visual/dir_setting/vazz
	icon_state = "cultout"

/// While the arena shield or the final duo phase is active, damage to Vazz is blocked. Healing and forced damage (forced) still work.
/mob/living/simple_animal/hostile/megafauna/vazz/adjustHealth(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	damage_type = BRUTE,
	forced = FALSE,
)
	if(!forced && amount > 0 && (final_active || world.time < arena_shield_until))
		return FALSE
	return ..()
/// During the arena, the charge punish window, a leap, or the final duo phase, Vazz cannot walk. Deliberate forceMove teleports remain available for scripted relocations such as the post-victory landing.
/mob/living/simple_animal/hostile/megafauna/vazz/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	if(final_active || world.time < arena_shield_until || world.time < charge_punish_until || leaping)
		return FALSE
	// No walking, pushing or throwing from solid ground onto lava or liquid plasma.
	if(islava(get_turf(newloc)) && !islava(get_turf(src)))
		return FALSE
	return ..()

/// Vazz's companion and its hallucinations charge straight through him instead of colliding.
/mob/living/simple_animal/hostile/megafauna/vazz/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/bubblegum_mover = mover
	if(istype(bubblegum_mover) && bubblegum_mover.is_vazz_summon)
		return TRUE

// --------------------------------------------------------------------------
// Player control
// --------------------------------------------------------------------------

/datum/action/innate/megafauna_attack/vazz_charge
	name = "Рывок"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы готовитесь к рывку.")
	chosen_attack_num = 1

/datum/action/innate/megafauna_attack/vazz_cross
	name = "Крестовой разряд"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы готовите крестовой разряд.")
	chosen_attack_num = 2

/datum/action/innate/megafauna_attack/vazz_shot
	name = "Выстрел с телепортом"
	button_icon = 'icons/obj/weapons/projectile.dmi'
	button_icon_state = "shotgun"
	chosen_message = span_colossus_alt("Вы телепортируетесь и стреляете веером.")
	chosen_attack_num = 3

/datum/action/innate/megafauna_attack/vazz_blasters
	name = "Бластеры черепа"
	button_icon = 'icons/obj/weapons/projectile.dmi'
	button_icon_state = "pistol"
	chosen_message = span_colossus_alt("Вы призываете черепа.")
	chosen_attack_num = 4

/datum/action/innate/megafauna_attack/vazz_arena
	name = "Арена"
	button_icon = 'icons/effects/effects.dmi'
	button_icon_state = "at_shield2"
	chosen_message = span_colossus_alt("Вы замыкаете арену вокруг цели.")
	chosen_attack_num = 5

/// Destabilizer shot only: no melee strike, no teleport, and no replacement of existing shots.
/datum/action/innate/megafauna_attack/vazz_crusher
	name = "Крашер"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы целитесь из крашера.")
	chosen_attack_num = 6

/// Infected swarm of hounds hounds. Added after the crusher so that the existing action numbers stay unchanged.
/datum/action/innate/megafauna_attack/vazz_hounds
	name = "Гончие"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы призываете зараженный рой гончих.")
	chosen_attack_num = 7

/datum/action/innate/megafauna_attack/vazz_blood_leap
	name = "Кровавый прыжок"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы готовитесь к прыжку и сокрушительному удару.")
	chosen_attack_num = 8

// --------------------------------------------------------------------------
// Melee combat and attack selection
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_lose_target()
	// The inherited proc unregisters the old target's deletion signal and stops managed chasing.
	lose_target()
	// Stop Vazz's separate native walk controller as well.
	walk(src, 0)

/mob/living/simple_animal/hostile/megafauna/vazz/AttackingTarget()
	if(final_active || recovery_time >= world.time)
		return
	var/mob/living/devoured_corpse
	if(isliving(target))
		var/mob/living/current_target = target
		if(!vazz_can_harm(current_target))
			vazz_lose_target() // neutral Kidan
			return
		if(current_target.stat == DEAD)
			var/mob/living/living_target = vazz_find_living_target()
			if(living_target)
				GiveTarget(living_target)
				return
			if(!enraged)
				// Normal mode: bodies are neither handled nor consumed (the standard feeding ends with gibbing).
				vazz_lose_target()
				return
			devoured_corpse = current_target // hard mode: standard devouring
	melee_streak++
	. = ..()
	if(devoured_corpse && QDELETED(devoured_corpse))
		vazz_gib_quip(devoured_corpse)

/**
 * Standard megafauna devouring of a body (gib).
 *
 * Disabled in normal mode: the player remains as a corpse. In hard mode it works as before; if it actually ends in a gib, vazz_gib_quip() plays a short line.
 *
 * Arguments:
 * * L - The mob to devour.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/devour(mob/living/L)
	if(!enraged || !L)
		return FALSE

	var/was_alive_object = !QDELETED(L)
	. = ..()
	if(was_alive_object && QDELETED(L))
		vazz_gib_quip(L)
/// A line spoken on an actual gib, once per death.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_gib_quip(mob/living/gibbed_mob)
	if(!enraged || !length(gib_lines) || !gibbed_mob)
		return
	var/uid = gibbed_mob.UID()
	if(gib_quip_uid == uid)
		return
	gib_quip_uid = uid
	say(pick(gib_lines))

/**
 * Picks the target of Vazz's attacks from the candidates found by the hostile AI.
 *
 * While living targets exist, corpses are not considered; in normal mode corpses are never targets at all. Targets rejected by vazz_can_harm() are filtered out. During a fight outside the territory the initiator of the fight takes priority over other players nearby.
 *
 * Arguments:
 * * Targets - List of candidate atoms provided by the hostile AI.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/PickTarget(list/Targets)
	var/list/eligible = list()
	var/list/living_targets = list()
	for(var/atom/candidate in Targets)
		if(isliving(candidate))
			var/mob/living/L = candidate
			if(!vazz_can_harm(L))
				continue
			if(L.stat == DEAD)
				if(!enraged)
					continue
			else
				living_targets += L
		eligible += candidate
	// Fight outside the territory: the main target is whoever started it, not random players nearby.
	var/mob/living/initiator = vazz_initiator()
	if(initiator && (initiator in living_targets) && vazz_excursion())
		return initiator
	if(length(living_targets))
		return ..(living_targets)
	return ..(eligible)

/mob/living/simple_animal/hostile/megafauna/vazz/OpenFire(the_target)
	if(stat == DEAD || world.time < busy_until || world.time < ranged_cooldown)
		return
	var/atom/aim_target = the_target || target
	// Corpses are not targets while living ones are nearby.
	if(!client && isliving(aim_target))
		var/mob/living/aim_living = aim_target
		if(aim_living.stat == DEAD)
			aim_target = vazz_find_living_target() || aim_target
	var/turf/aim_turf = get_turf(aim_target)
	// Do not attack a target on another Z level or off the map.
	if(!aim_turf || aim_turf.z != z)
		return
	// The final attack outranks every regular one. While it runs, vazz_duo_coordinate() starts the independent support attacks.
	if(!client && (final_active || vazz_duo_try_start(aim_target)))
		return
	// Melee window: while the target is close, Vazz fights instead of launching the next attack.
	if(!client && world.time < melee_until && get_dist(src, aim_turf) <= VAZZ_MELEE_WINDOW_DISTANCE)
		return
	// Several players: the one attacked least recently gets the directed attack. Manual control does not replace the target.
	if(!client)
		var/atom/selected_target = vazz_select_attack_target(aim_target)
		if(!selected_target)
			return
		aim_target = selected_target
		aim_turf = get_turf(aim_target)
		if(!aim_turf || aim_turf.z != z)
			return

	var/attack_type
	if(client)
		attack_type = chosen_attack
		// During the final phase Vazz may only support from his position; no charge, teleport, arena or Blood Leap.
		if(final_active && !(attack_type == VAZZ_ATTACK_CROSS || attack_type == VAZZ_ATTACK_BLASTERS || attack_type == VAZZ_ATTACK_HOUNDS))
			return
	else
		attack_type = vazz_choose_attack(aim_turf)
	melee_streak = 0
	if(!client)
		vazz_announce_target(aim_target) // target mark and warning (only when there are several players)

	switch(attack_type)
		if(VAZZ_ATTACK_CHARGE)
			vazz_charge_attack(aim_target)
		if(VAZZ_ATTACK_CROSS)
			vazz_cross_attack(aim_target)
		if(VAZZ_ATTACK_SHOT)
			vazz_shot_attack(aim_target)
		if(VAZZ_ATTACK_BLASTERS)
			vazz_blasters_attack(aim_target)
		if(VAZZ_ATTACK_ARENA)
			vazz_arena_attack(aim_target)
		if(VAZZ_ATTACK_CRUSHER)
			vazz_crusher_attack(aim_target)
		if(VAZZ_ATTACK_HOUNDS)
			vazz_hounds_attack(aim_target)
		if(VAZZ_ATTACK_BLOOD_LEAP)
			vazz_blood_leap_attack(aim_target)

/**
 * Chooses the AI's next attack.
 *
 * Priority: the arena, the teleport shot (against players that stay point-blank), the charge (gap closer), the occasional leap, then the main sequence. In normal mode there is only one arena, after which the second phase starts; in hard mode the arena repeats on a cooldown. In the second phase Vazz does not retreat from players that stay in melee range and uses the charge from a shorter distance. The main cycle (attack_sequence) is not changed by this.
 *
 * Arguments:
 * * aim_turf - Turf of the target, used for the charge distance check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_choose_attack(turf/aim_turf)
	// The arena is not used on the station: its barriers would trap bystanders. An owed final attack comes before it.
	if(vazz_is_wounded() && world.time >= arena_ready_at && (enraged || !phase_two) && !vazz_on_station() && !final_pending)
		return VAZZ_ATTACK_ARENA
	if(!phase_two && melee_streak >= VAZZ_MELEE_STREAK_LIMIT)
		// The target has stood point-blank for too long: leave and shoot; the cycle does not advance.
		return VAZZ_ATTACK_SHOT
	var/charge_distance = phase_two ? VAZZ_PHASE2_CHARGE_FAR_DISTANCE : VAZZ_CHARGE_FAR_DISTANCE
	if(world.time >= charge_ready_at && get_dist(src, aim_turf) >= charge_distance)
		return VAZZ_ATTACK_CHARGE
	// The leap is an extra option with its own cooldown. It does not advance the main cycle.
	var/aim_distance = get_dist(src, aim_turf)
	if(world.time >= leap_ready_at && aim_distance >= VAZZ_LEAP_MIN_DISTANCE && aim_distance <= VAZZ_LEAP_MAX_DISTANCE && prob(VAZZ_LEAP_CHANCE))
		return VAZZ_ATTACK_BLOOD_LEAP
	var/next_attack = attack_sequence[combo_step]
	combo_step = (combo_step % length(attack_sequence)) + 1
	return next_attack

// --------------------------------------------------------------------------
// Hard mode (enraged)
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/enrage()
	. = ..()
	if(!.)
		return
	visible_message(span_warning("Свет в пластинах H.E.C.K. Mk II на [declent_ru(PREPOSITIONAL)] становится ярче."))
	for(var/mob/living/L in range(aggro_vision_range, src))
		vazz_bind(L)

/mob/living/simple_animal/hostile/megafauna/vazz/unrage()
	. = ..()
	for(var/mob/living/L in GLOB.mob_list)
		var/datum/status_effect/bubblegum_curse/curse = L.has_status_effect(/datum/status_effect/bubblegum_curse/vazz)
		if(curse && curse.source_UID == UID())
			qdel(curse)

/mob/living/simple_animal/hostile/megafauna/vazz/GiveTarget(new_target)
	// Do not target a neutral Kidan or ordinary living fauna.
	if(isliving(new_target) && !vazz_can_harm(new_target))
		return FALSE
	. = ..()
	if(!client && target == new_target)
		var/mob/living/acquired_target = vazz_duo_player_of(target) // a mech or a pod counts through its pilot
		if(acquired_target && acquired_target.stat != DEAD && vazz_can_harm(acquired_target))
			combat_resume_until = world.time + VAZZ_COMBAT_REACQUIRE_GRACE
	if(enraged && target == new_target && isliving(target))
		vazz_bind(target)

/// Living Ash Walkers bypass the shared-faction check; ordinary living fauna are never combat targets.
/mob/living/simple_animal/hostile/megafauna/vazz/CanAttack(atom/the_target)
	if(vazz_station_pacified() && !isliving(the_target) && !ismecha(the_target) && !isspacepod(the_target))
		return FALSE // Peaceful station: no turrets or other objects. Vehicles are judged by their occupant in the parent proc.
	if(isliving(the_target))
		var/mob/living/L = the_target
		if(!vazz_can_harm(L))
			return FALSE
		if(vazz_is_ashwalker(L) && L.stat != DEAD)
			return TRUE
	return ..()

/// Applies a curse that prevents escape. The existing Bubblegum effect is used temporarily.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_bind(mob/living/L)
	if(!L.client || L.stat == DEAD || !vazz_can_harm(L) || L.has_status_effect(/datum/status_effect/bubblegum_curse) || L.has_status_effect(/datum/status_effect/bubblegum_curse/vazz))
		return
	L.apply_status_effect(/datum/status_effect/bubblegum_curse/vazz, src)

// --------------------------------------------------------------------------
// State and scaling
// --------------------------------------------------------------------------

/// Below half health Vazz acts more harshly.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_wounded()
	return health <= maxHealth * 0.5

/// Speeds up preparation and recovery: below 50% health and in enraged mode.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_time(base_time)
	var/multiplier = 1
	if(vazz_is_wounded())
		multiplier *= 0.85
	if(enraged)
		multiplier *= 0.85
	return round(base_time * multiplier)

/// Enraged mode increases damage.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_damage(base_damage)
	return round(base_damage * (enraged ? 1.25 : 1))

/**
 * Blocks new attacks and melee for the whole duration of an attack (preparation plus recovery).
 *
 * Afterwards a melee window opens (longer in the second phase). Also sets the recovery time and stops any walking.
 *
 * Arguments:
 * * duration - Total time Vazz stays busy.
 * * recovery - The last part of duration that is recovery (see VAZZ_SWAT_DURING_RECOVERY).
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_lock_state(duration, recovery = 0)
	busy_until = world.time + duration
	swat_until = busy_until - (VAZZ_SWAT_DURING_RECOVERY ? 0 : recovery)
	melee_until = busy_until + (phase_two ? VAZZ_PHASE2_MELEE_WINDOW : VAZZ_MELEE_WINDOW)
	SetRecoveryTime(duration)
	walk(src, 0)

/// A rare, restrained line. In the final phase it goes straight to the participants' chat.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_speak(chance)
	if(!length(quiet_lines) || !prob(chance))
		return
	if(final_active)
		vazz_duo_say(pick(quiet_lines))
		return
	say(pick(quiet_lines))

/// Sends a final phase line to the chat of everyone still taking part, however far away they are.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_say(line)
	for(var/participant_uid in final_participants)
		if(final_phase_escapees[participant_uid])
			continue
		var/datum/weakref/participant_ref = final_participants[participant_uid]
		var/mob/living/participant = participant_ref?.resolve()
		if(participant)
			to_chat(participant, span_colossus("<b>[line]</b>"))

/**
 * Vazz's guard, repeated every 0.2 seconds while he is alive.
 *
 * 1) Keeps trophies (for example the watcher's wing) from delaying his attacks by pushing ranged_cooldown.
 * 2) Swats those standing right next to him while he is preparing and carrying out an attack (see VAZZ_SWAT_DURING_RECOVERY).
 * It also drops a target that has become invalid while station pacifism is in effect (see vazz_station_pacified); a recorded attacker is kept.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_guard_tick()
	if(QDELETED(src) || stat == DEAD)
		return
	vazz_lava_recover()
	var/cooldown_cap = max(world.time, busy_until)
	if(ranged_cooldown > cooldown_cap)
		ranged_cooldown = cooldown_cap
	vazz_duo_check_threshold()
	if(!client && target)
		var/mob/living/active_target = vazz_duo_player_of(target) // a mech or a pod counts through its pilot
		if(active_target && active_target.stat != DEAD && vazz_can_harm(active_target))
			combat_resume_until = world.time + VAZZ_COMBAT_REACQUIRE_GRACE
	if(!final_active && world.time < swat_until && world.time >= next_swat_at)
		vazz_swat()
	if(target && vazz_station_pacified() && !vazz_target_ok(target))
		vazz_lose_target() // Peaceful station: only a recorded attacker may stay a target
	addtimer(CALLBACK(src, PROC_REF(vazz_guard_tick)), 2)

/// Swat: damages every living creature around (diagonals too), once per VAZZ_SWAT_INTERVAL.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_swat()
	// The punish window after a complete charge series is a safe window to hit Vazz (other attacks keep swatting).
	if(world.time < swat_suppressed_until)
		return
	var/list/already_hit = list()
	for(var/mob/living/victim in range(1, src))
		vazz_hit(victim, vazz_damage(VAZZ_SWAT_DAMAGE), BRUTE, already_hit, "[DECLENT_RU_CAP(src, NOMINATIVE)] отмахивается от вас.")
	if(length(already_hit))
		next_swat_at = world.time + VAZZ_SWAT_INTERVAL
		playsound(src, 'sound/weapons/rapierhit.ogg', 100, TRUE, -1)

/// The nearest living target. Corpses are considered last.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_find_living_target()
	var/mob/living/best_target
	var/best_dist = INFINITY
	for(var/mob/living/L in range(aggro_vision_range, src))
		if(L == src || L.stat == DEAD || !vazz_can_harm(L))
			continue
		var/target_dist = get_dist(src, L)
		if(target_dist < best_dist)
			best_dist = target_dist
			best_target = L
	return best_target

/// Shield: Vazz is invulnerable for the given duration (see adjustHealth). It expires on its own even if the attack is interrupted.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shield_on(duration)
	arena_shield_until = world.time + duration
	if(arena_shield_overlay)
		return
	arena_shield_overlay = mutable_appearance('icons/effects/effects.dmi', "shield-cult")
	add_overlay(arena_shield_overlay)
	addtimer(CALLBACK(src, PROC_REF(vazz_shield_expire)), duration + 1 SECONDS)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shield_expire()
	if(QDELETED(src))
		return
	if(world.time >= arena_shield_until)
		vazz_shield_off()
	else if(arena_shield_overlay)
		// The shield was extended (see vazz_arena_extend): check again when the new time runs out.
		addtimer(CALLBACK(src, PROC_REF(vazz_shield_expire)), arena_shield_until - world.time + 1 SECONDS)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shield_off()
	arena_shield_until = 0
	if(!arena_shield_overlay)
		return
	cut_overlay(arena_shield_overlay)
	arena_shield_overlay = null

/// Instant teleport with smoke and an afterimage. An unsafe destination is replaced by a safe cell next to it; returns FALSE if there is none.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blink(turf/destination)
	var/turf/origin = get_turf(src)
	if(!origin)
		return FALSE
	destination = vazz_safe_landing(destination)
	if(!destination)
		return FALSE
	new /obj/effect/temp_visual/decoy/fading/halfsecond(origin, src)
	new /obj/effect/temp_visual/small_smoke/halfsecond(origin)
	forceMove(destination)
	new /obj/effect/temp_visual/small_smoke/halfsecond(destination)
	playsound(destination, 'sound/weapons/punchmiss.ogg', 40, TRUE, -1)
	return TRUE

/// Whether Vazz may be placed on this cell.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_turf_safe(turf/T)
	return T && T.z == z && !T.density && !islava(T) && !ischasm(T) && !isspaceturf(T) && !T.is_blocked_turf(exclude_mobs = TRUE)

/// The destination itself if it is safe, otherwise the nearest safe cell around it, or null.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_safe_landing(turf/destination)
	if(!destination || destination.z != z)
		return null
	if(vazz_turf_safe(destination))
		return destination
	return vazz_find_safe_turf(destination, VAZZ_SAFE_BLINK_RADIUS)

/**
 * The nearest safe cell within radius of center, or null.
 *
 * A cell behind a chasm is never taken. The rest are ranked by: no wall in between, then an allowed area, then distance in steps.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_find_safe_turf(turf/center, radius)
	var/turf/best
	var/best_score = INFINITY
	for(var/turf/candidate in RANGE_TURFS(radius, center))
		if(!vazz_turf_safe(candidate))
			continue
		var/score = abs(candidate.x - center.x) + abs(candidate.y - center.y)
		if(!vazz_area_allowed(candidate))
			score += 100
		if(score >= best_score)
			continue
		var/behind_chasm = FALSE
		var/behind_wall = FALSE
		for(var/turf/line_turf as anything in get_line(center, candidate))
			if(ischasm(line_turf))
				behind_chasm = TRUE
				break
			if(line_turf.density)
				behind_wall = TRUE
		if(behind_chasm)
			continue
		if(behind_wall)
			score += 1000
		if(score < best_score)
			best = candidate
			best_score = score
	return best

/// Defensive measure: something left Vazz standing on lava, so he is moved to the nearest safe cell at once. Chasms are not handled.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_lava_recover()
	if(leaping || final_active || world.time < lava_recovery_at)
		return
	var/turf/here = get_turf(src)
	if(!islava(here))
		return
	var/turf/refuge = vazz_find_safe_turf(here, VAZZ_LAVA_RECOVERY_RADIUS)
	if(!refuge)
		lava_recovery_at = world.time + VAZZ_LAVA_RECOVERY_RETRY
		return
	walk(src, 0)
	GLOB.move_manager.stop_looping(src)
	vazz_blink(refuge)
	nav_path = null
	nav_goal = null
	patrol_last_pos = null

// --------------------------------------------------------------------------
// Neutrality toward Kidans
// --------------------------------------------------------------------------

/// Whether this is a Kidan. The species is determined by the /datum/species/kidan datum (the mob's name, clothing and faction are not used).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_kidan(mob/living/L)
	if(!ishuman(L))
		return FALSE
	var/mob/living/carbon/human/H = L
	if(!H.dna)
		return FALSE
	return iskidan(H)

/// A neutral Kidan: one who has not attacked Vazz first and has not activated hard mode. The rule is the same in both modes.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_neutral(mob/living/L)
	if(!vazz_is_kidan(L))
		return FALSE
	return !provoked_kidans[L.UID()]

/**
 * Checks whether a mob is an Ash Walker of either type.
 *
 * Both /datum/species/unathi/ashwalker and its subtype /shaman are enemies of Vazz: they are neither neutral nor allies. The check is needed so that the shared faction does not protect them from the combat system, and so that their bodies are not rescued through the portal.
 *
 * Arguments:
 * * L - Mob to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_ashwalker(mob/living/L)
	if(!ishuman(L))
		return FALSE
	var/mob/living/carbon/human/H = L
	if(!H.dna)
		return FALSE
	return isashwalker(H)

/// Whether Vazz is on the station.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_on_station()
	return is_station_level(z)

/// Station pacifism is in effect: Vazz is on the station and the station_pacifism variable is enabled. Always read the current value.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_station_pacified()
	return station_pacifism && vazz_on_station()

/**
 * Checks whether a turf lies in an area Vazz may visit on his own.
 *
 * Danger areas are allowed. Every other Lavaland outdoors area (including the outpost and the plain unexplored area) is forbidden. The danger check must come first because danger is a subtype of unexplored. Anything that is not an outdoors area is allowed, and so is any turf off the mining level.
 *
 * Arguments:
 * * T - Turf to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_area_allowed(turf/T)
	if(!T)
		return FALSE
	if(!is_mining_level(T.z))
		return TRUE
	var/area/A = get_area(T)
	if(!A)
		return FALSE
	// Mine/outpost areas are traversable only by the escape route, never as patrol destinations.
	if(istype(A, /area/mine))
		return FALSE
	if(istype(A, /area/lavaland/surface/outdoors/unexplored/danger))
		return TRUE
	// All other Lavaland outdoors areas (including the outpost and unexplored) are not patrol goals.
	if(istype(A, /area/lavaland/surface/outdoors))
		return FALSE
	return TRUE

/**
 * Checks whether a turf may be used by the route that leads Vazz back out of a forbidden area.
 *
 * Allowed: normal patrol areas (danger and non-outdoors), the intermediate unexplored area, the specific area Vazz is escaping from, and the mine/outpost area network as transit only. Mine areas are never patrol goals: vazz_area_allowed() remains unchanged.
 *
 * Arguments:
 * * T - Turf to check.
 * * escape_origin_area - The area Vazz is escaping from.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_area_escape_passable(turf/T, area/escape_origin_area)
	if(!T)
		return FALSE
	if(vazz_area_allowed(T))
		return TRUE
	var/area/A = get_area(T)
	if(!A)
		return FALSE
	if(A == escape_origin_area)
		return TRUE
	// The outpost/mine areas are transit corridors only. They are intentionally NOT added to vazz_area_allowed(),
	// so Vazz can cross them while escaping but will never choose them as patrol destinations.
	if(istype(A, /area/mine))
		return TRUE
	return istype(A, /area/lavaland/surface/outdoors/unexplored)

/// This mob attacked Vazz itself and Vazz still remembers it.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_attacker(mob/living/L)
	return (attackers[L.UID()] || 0) > world.time

/// The initiator of the fight, if still alive and not forgotten.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_initiator()
	if(combat_initiator && (QDELETED(combat_initiator) || combat_initiator.stat == DEAD || !vazz_is_attacker(combat_initiator)))
		combat_initiator = null
	return combat_initiator

/// A fight outside the territory: Vazz left it himself or the initiator is outside it.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_excursion()
	if(!vazz_area_allowed(get_turf(src)))
		return TRUE
	var/mob/living/initiator = vazz_initiator()
	return initiator && !vazz_area_allowed(get_turf(initiator))

/**
 * Checks whether the target may be harmed.
 *
 * - On the station, while station pacifism is in effect (see vazz_station_pacified), only a mob that attacked Vazz itself and is still remembered (see vazz_is_attacker) can be harmed. Everyone else, including bystanders next to the aggressor and /mob/living/silicon, stays neutral. With station_pacifism disabled the station follows the ordinary rules below.
 * - A neutral Kidan may not be harmed until they attack Vazz themselves (see vazz_note_provoker).
 * - A shared faction protects allies, except Ash Walkers of both types. Ordinary living fauna are explicitly excluded from combat targets.
 * - Outside the territory only those who attacked Vazz themselves can be harmed: otherwise a player could safely stand beyond the border, and bystanders near the pursued player do not become targets.
 *
 * All attacks, target selection, the curse, swats, beams, projectiles and lightning go through this filter.
 *
 * Arguments:
 * * L - Mob to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_can_harm(mob/living/L)
	if(!istype(L) || L == src)
		return FALSE
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/companion = L
	if(istype(companion) && companion.summoner == src)
		return FALSE // The companion is off limits, whatever its faction says.
	var/station_pacified = vazz_station_pacified()
	if(station_pacified && !vazz_is_attacker(L))
		return FALSE // Peaceful station: only a remembered attacker is a valid target.
	if(vazz_is_neutral(L))
		return FALSE
	if(vazz_valid_prey(L))
		return FALSE // Ordinary living fauna are not combat targets; suitable corpses are handled by the feeding task.
	if(!vazz_is_ashwalker(L) && length(faction & L.faction))
		return FALSE
	if(station_pacified)
		return TRUE // A remembered attacker: the territory border does not apply on the station.
	if(vazz_area_allowed(get_turf(L)) && vazz_area_allowed(get_turf(src)))
		return TRUE
	return vazz_is_attacker(L)

/**
 * Records someone who attacked Vazz.
 *
 * A Kidan loses neutrality only if they attacked themselves (including the owner of a projectile). Environmental damage and hits by other players provoke no one. The first attacker becomes the initiator of the fight.
 *
 * Arguments:
 * * attacker - The atom that attacked Vazz; only living mobs are recorded.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_note_provoker(atom/attacker)
	if(!isliving(attacker))
		return
	var/mob/living/L = attacker
	if(L == src)
		return
	var/uid = L.UID()
	if(vazz_is_kidan(L))
		provoked_kidans[uid] = TRUE
	attackers[uid] = world.time + VAZZ_ATTACKER_MEMORY
	if(length(attackers) > 30)
		for(var/old_uid in attackers.Copy())
			if(attackers[old_uid] <= world.time)
				attackers -= old_uid
	if(!vazz_initiator())
		combat_initiator = L

/mob/living/simple_animal/hostile/megafauna/vazz/attackby(obj/item/I, mob/user, ...)
	if(user && user.a_intent != INTENT_HELP)
		vazz_note_provoker(user)
	return ..()

/mob/living/simple_animal/hostile/megafauna/vazz/bullet_act(obj/projectile/P, ...)
	if(P)
		vazz_note_provoker(P.firer)
	return ..()

/mob/living/simple_animal/hostile/megafauna/vazz/attack_hand(mob/user, ...)
	if(user && user.a_intent == INTENT_HARM)
		vazz_note_provoker(user)
	return ..()

/// A thrown item that can hurt records its thrower (the parent proc resolves the thrower the same way).
/mob/living/simple_animal/hostile/megafauna/vazz/hitby(atom/movable/AM, skipcatch, hitpush = TRUE, blocked = FALSE, datum/thrownthing/throwingdatum)
	if(!blocked && isitem(AM))
		var/obj/item/thrown_item = AM
		if(thrown_item.throwforce)
			vazz_note_provoker(locateUID(thrown_item.thrownby))
	return ..()

/// Melee attacks by simple animals. Friendly nudges (no damage, or a player animal on help intent) are not attacks.
/mob/living/simple_animal/hostile/megafauna/vazz/attack_animal(mob/living/simple_animal/M)
	if(M && M.melee_damage_upper > 0 && !(M.a_intent == INTENT_HELP && M.ckey))
		vazz_note_provoker(M)
	return ..()

/// Melee attacks by basic mobs.
/mob/living/simple_animal/hostile/megafauna/vazz/attack_basic_mob(mob/living/basic/user, list/modifiers)
	if(user && user.melee_damage > 0)
		vazz_note_provoker(user)
	return ..()

/// Alien claws (harm intent).
/mob/living/simple_animal/hostile/megafauna/vazz/attack_alien(mob/living/carbon/alien/humanoid/M)
	if(M && M.a_intent == INTENT_HARM)
		vazz_note_provoker(M)
	return ..()

/// Larva bites (any intent but help).
/mob/living/simple_animal/hostile/megafauna/vazz/attack_larva(mob/living/carbon/alien/larva/L)
	if(L && L.a_intent != INTENT_HELP)
		vazz_note_provoker(L)
	return ..()

/// Slime attacks.
/mob/living/simple_animal/hostile/megafauna/vazz/attack_slime(mob/living/simple_animal/slime/M)
	if(M && stat != DEAD)
		vazz_note_provoker(M)
	return ..()

/// Mech melee: the pilot is the attacker (harm intent, as in the parent proc).
/mob/living/simple_animal/hostile/megafauna/vazz/mech_melee_attack(obj/mecha/mech, obj/item/mecha_parts/mecha_equipment/selected_module = null)
	if(mech?.occupant && mech.occupant.a_intent == INTENT_HARM)
		vazz_note_provoker(mech.occupant)
	return ..()

// --------------------------------------------------------------------------
// Fighting several players: target selection, marking, cancellation
// --------------------------------------------------------------------------

/// The target of a directed attack is still valid (the object exists, it is not an ally or a neutral Kidan, and it is on this Z level). While station pacifism is in effect only a recorded attacker, or a vehicle with one inside, is valid.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_target_ok(atom/T)
	if(QDELETED(T))
		return FALSE
	var/turf/T_turf = get_turf(T)
	if(!T_turf || T_turf.z != z)
		return FALSE
	if(isliving(T))
		var/mob/living/L = T
		return vazz_can_harm(L)
	if(vazz_station_pacified())
		// Peaceful station: no turrets, machinery or other objects. A vehicle counts only while a recorded attacker is inside.
		var/mob/living/pilot
		if(ismecha(T))
			var/obj/mecha/mech = T
			pilot = mech.occupant
		else if(isspacepod(T))
			var/obj/spacepod/pod = T
			pilot = pod.pilot
		return pilot && vazz_can_harm(pilot)
	return TRUE

/// Line of sight between turfs: there are no walls or rocks on the way.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_line_clear(turf/from_turf, turf/to_turf)
	for(var/turf/line_turf as anything in get_line(from_turf, to_turf))
		if(line_turf == from_turf || line_turf == to_turf)
			continue
		if(line_turf.density)
			return FALSE
	return TRUE

/// A fight participant: a living valid player within the combat radius on this Z level who can be reached.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_valid_combat_target(mob/living/L)
	if(QDELETED(L) || L.stat == DEAD || !vazz_can_harm(L))
		return FALSE
	if(final_active && final_phase_escapees[L.UID()])
		return FALSE // A participant who abandoned the duo is no longer selected by Vazz or his hounds.
	var/turf/L_turf = get_turf(L)
	var/turf/here = get_turf(src)
	if(!L_turf || !here || L_turf.z != here.z || get_dist(here, L_turf) > VAZZ_COMBAT_RADIUS)
		return FALSE
	return vazz_line_clear(here, L_turf)

/// Players taking part in the fight. A player's mere presence does not start a fight: the list is only built when a fight is already under way.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_combat_candidates()
	var/list/result = list()
	for(var/mob/living/L as anything in vazz_clients_near(get_turf(src), VAZZ_COMBAT_RADIUS))
		if(vazz_valid_combat_target(L))
			result += L
	return result

/// Living players within radius of center, standing on a turf of the same Z level. Walks the clients of that Z level instead of scanning every atom in range().
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_clients_near(turf/center, radius)
	var/list/result = list()
	if(!center)
		return result
	for(var/mob/living/L as anything in SSmobs.clients_by_zlevel[center.z])
		if(!isliving(L) || L.stat == DEAD || !isturf(L.loc) || get_dist(center, L) > radius)
			continue
		result += L
	return result

/**
 * Chooses the target of a directed attack.
 *
 * With one participant Vazz works with them; with several he takes the one attacked least recently (the nearest on a tie). The list is recomputed before every attack. During a fight outside the territory the initiator is chosen.
 *
 * Arguments:
 * * current - The current target, used when there are no other participants.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_select_attack_target(atom/current)
	var/list/candidates = vazz_combat_candidates()
	if(!length(candidates))
		return vazz_target_ok(current) ? current : null
	// Fight outside the territory: directed attacks go to the initiator; Vazz does not pick the other participants.
	if(vazz_excursion())
		var/mob/living/initiator = vazz_initiator()
		if(initiator && (initiator in candidates))
			last_targeted[initiator.UID()] = world.time
			return initiator
	if(length(candidates) == 1 && (current in candidates))
		return current
	var/mob/living/best
	var/best_time = INFINITY
	var/best_dist = INFINITY
	for(var/mob/living/L as anything in candidates)
		var/last_time = last_targeted[L.UID()] || 0
		var/dist = get_dist(src, L)
		if(last_time < best_time || (last_time == best_time && dist < best_dist))
			best = L
			best_time = last_time
			best_dist = dist
	if(best)
		last_targeted[best.UID()] = world.time
		if(length(last_targeted) > 30)
			last_targeted.Cut(1, 11)
	return best

/// Reacquires a nearby combatant before patrol or idle tasks can resume after a temporary target loss. Only someone the AI itself would accept is taken: otherwise it would drop the target again at once and the two would repeat this every patrol tick.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_reacquire_nearby_target()
	if(client || target || final_active || stat == DEAD)
		return FALSE
	var/mob/living/reacquired = vazz_select_attack_target(null)
	if(!reacquired)
		// vazz_combat_candidates() lists only players standing on a turf: the pilot of a mech or a pod is looked for here.
		var/best_dist = INFINITY
		for(var/mob/living/pilot as anything in SSmobs.clients_by_zlevel[z])
			if(!isliving(pilot) || !(ismecha(pilot.loc) || isspacepod(pilot.loc)) || !vazz_valid_combat_target(pilot))
				continue
			var/pilot_dist = get_dist(src, pilot)
			if(pilot_dist < best_dist)
				best_dist = pilot_dist
				reacquired = pilot
	if(!reacquired || !vazz_valid_combat_target(reacquired) || !CanAttack(reacquired))
		return FALSE
	GiveTarget(reacquired)
	if(target != reacquired)
		return FALSE
	combat_resume_until = world.time + VAZZ_COMBAT_REACQUIRE_GRACE
	vazz_task_clear()
	return TRUE

/// Hands out targets in turn: while there are participants not yet covered, the same one is not picked again.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_distribute_targets(list/targets, count)
	var/list/result = list()
	if(!length(targets))
		return result
	var/list/pool = list()
	for(var/i in 1 to count)
		if(!length(pool))
			pool = targets.Copy()
		var/picked = pick(pool)
		pool -= picked
		result += picked
	return result

/**
 * Shows a short visible mark over the chosen player and warns them.
 *
 * Only used when there are several participants (otherwise there is nothing to choose from). The message is sent to a player at most once per VAZZ_MARK_MESSAGE_COOLDOWN.
 *
 * Arguments:
 * * aim_target - The chosen target; non-living atoms are ignored.
 * * participant_count - Number of participants, if the caller already knows it (an arena wave). Otherwise it is counted.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_announce_target(atom/aim_target, participant_count)
	if(!isliving(aim_target))
		return
	var/mob/living/L = aim_target
	if(QDELETED(L) || L.stat == DEAD || !L.client)
		return
	if(isnull(participant_count))
		participant_count = length(vazz_combat_candidates())
	if(participant_count < 2)
		return
	var/uid = L.UID()
	if(!target_marks[uid])
		var/mutable_appearance/mark = mutable_appearance('icons/effects/effects.dmi', "at_shield2", ABOVE_MOB_LAYER)
		L.add_overlay(mark)
		target_marks[uid] = list(L, mark)
		addtimer(CALLBACK(src, PROC_REF(vazz_unmark_target), uid), VAZZ_MARK_DURATION)
	if(world.time >= (mark_message_until[uid] || 0))
		mark_message_until[uid] = world.time + VAZZ_MARK_MESSAGE_COOLDOWN
		to_chat(L, span_userdanger("Вазз выбрал вас следующей целью!"))
		if(length(mark_message_until) > 30)
			mark_message_until.Cut(1, 11)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_unmark_target(uid)
	var/list/entry = target_marks[uid]
	if(!entry)
		return
	target_marks -= uid
	var/mob/living/L = entry[1]
	if(!QDELETED(L))
		L.cut_overlay(entry[2])

/// Removes all marks (attack cancelled, death, deletion).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_clear_marks()
	for(var/uid in target_marks.Copy())
		vazz_unmark_target(uid)
	target_marks.Cut()

/// The target became invalid: the directed attack is cancelled, the marks are removed, and Vazz is not left busy for nothing.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_cancel_attack(recovery = VAZZ_CANCEL_RECOVERY)
	vazz_clear_marks()
	vazz_pose_clear()
	vazz_lock_state(recovery, recovery)

// --------------------------------------------------------------------------
// Rescuing dead players. Hook: we watch the living players on this Z level and notice which of them died (after death
// the body's client may already have moved to a ghost, so the event comes from the watched list, not from the client).
// Normal mode: Vazz notices a death at any distance (within the territory), reaches the body (digging through rock if
// necessary) and only then moves it (with its equipment, without reviving) to a station beacon.
// Vazz does not rescue Ash Walkers of either type, but fights them as usual. Hard mode: bodies stay where they are.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_death_watch_tick()
	if(QDELETED(src) || stat == DEAD)
		return
	var/turf/here = get_turf(src)
	if(!here)
		addtimer(CALLBACK(src, PROC_REF(vazz_death_watch_tick)), VAZZ_DEATH_WATCH_IDLE_TICK)
		return
	// Only poll every second during combat on a mining level. Other situations use a slower tick.
	var/watch_interval = (is_mining_level(here.z) && target) ? VAZZ_DEATH_WATCH_TICK : VAZZ_DEATH_WATCH_IDLE_TICK
	addtimer(CALLBACK(src, PROC_REF(vazz_death_watch_tick)), watch_interval)
	// Prune deleted queued bodies even while combat prevents the patrol task selector from running.
	if(length(rescue_queue))
		for(var/uid in rescue_queue.Copy())
			var/datum/weakref/body_ref = rescue_queue[uid]
			if(!body_ref || !body_ref.resolve())
				rescue_queue -= uid
				handled_deaths -= uid
	if(vazz_on_station())
		watched_players.Cut()
		return
	// 1. Track the deaths of players noticed earlier. A client may already have moved to a ghost.
	if(length(watched_players))
		for(var/uid in watched_players.Copy())
			var/datum/weakref/player_ref = watched_players[uid]
			var/mob/living/L = player_ref ? player_ref.resolve() : null
			if(!L)
				watched_players -= uid
				continue
			var/turf/L_turf = get_turf(L)
			if(!L_turf || L_turf.z != here.z)
				watched_players -= uid
				continue
			if(L.stat == DEAD)
				vazz_on_player_death(L)
				watched_players -= uid
	// 2. Remember living players on this Z level, including cyborgs. SSmobs keeps this list updated on client/Z changes.
	// A player that is already watched is skipped: a watched player is alive, and the stale rescue state below was cleared when the player was added.
	for(var/mob/living/L as anything in SSmobs.clients_by_zlevel[here.z])
		if(L.stat == DEAD)
			continue
		var/uid = L.UID()
		if(uid in watched_players)
			continue
		if(!vazz_is_rescue_body_type(L))
			continue
		var/turf/L_turf = get_turf(L)
		if(!L_turf || L_turf.z != here.z)
			continue
		// A revived mob starts a new death episode, even if it keeps the same UID.
		watched_players[uid] = WEAKREF(L)
		handled_deaths -= uid
		rescue_queue -= uid
	// 3. Periodically discover bodies that already exist. Keep this slower global scan unchanged.
	if(!enraged && world.time >= next_rescue_body_scan)
		next_rescue_body_scan = world.time + VAZZ_TASK_SCAN_INTERVAL
		for(var/mob/living/L in GLOB.dead_mob_list)
			if(!vazz_valid_rescue_body(L))
				continue
			if(ishuman(L))
				var/mob/living/carbon/human/H = L
				if(!vazz_has_crew_identification(H))
					continue
			vazz_on_player_death(L)

/// A death was noticed: the body is queued for rescue (normal mode only). Once per body.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_on_player_death(mob/living/H)
	if(enraged || !vazz_valid_rescue_body(H))
		return // Hard mode, ineligible bodies, and bodies outside the territory are not rescued.
	var/uid = H.UID()
	if(uid in handled_deaths)
		return
	vazz_queue_rescue_body(H)

/// Adds a pending rescue claim and releases the claim of an evicted body.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_queue_rescue_body(mob/living/H)
	if(QDELETED(H) || !vazz_valid_rescue_body(H))
		return
	var/uid = H.UID()
	if(!(uid in handled_deaths))
		handled_deaths += uid
		if(length(handled_deaths) > 50)
			handled_deaths.Cut(1, 11)
	// Remove stale weak references before applying the queue limit.
	for(var/queued_uid in rescue_queue.Copy())
		var/datum/weakref/queued_ref = rescue_queue[queued_uid]
		if(!queued_ref || !queued_ref.resolve())
			rescue_queue -= queued_uid
			handled_deaths -= queued_uid
	if(!(uid in rescue_queue))
		rescue_queue[uid] = WEAKREF(H)
	var/turf/body_turf = get_turf(H)
	if(body_turf)
		nav_bad_goals -= vazz_rock_key(body_turf) // An old exploration failure must not blacklist a newly queued rescue.
	patrol_pause_until = 0
	nav_isolated_until = 0
	next_task_scan = 0
	if(!target && !final_active && current_task != VAZZ_TASK_RESCUE)
		vazz_task_clear()
		patrol_destination = null
		nav_path = null
		nav_goal = null
		nav_goal_since = 0
		nav_replan_at = 0
		patrol_last_pos = null
		patrol_stuck = 0
		vazz_nav_fallback_clear()
	if(length(rescue_queue) <= 5)
		return
	// Keep the newly added body and the active task; evicted pending deaths can be rediscovered.
	var/mob/living/active_task = vazz_resolve_task_target()
	for(var/queued_uid in rescue_queue.Copy())
		var/datum/weakref/queued_ref = rescue_queue[queued_uid]
		var/mob/living/queued_body = queued_ref ? queued_ref.resolve() : null
		if(!queued_body)
			rescue_queue -= queued_uid
			handled_deaths -= queued_uid
			continue
		if(queued_uid == uid || queued_body == active_task)
			continue
		rescue_queue -= queued_uid
		handled_deaths -= queued_uid
		return

/**
 * Finds a safe free turf near a valid beacon on the station.
 *
 * The checks are taken from the jaunter: teleportation is allowed and the beacon stands on a station level. Returns the turf, or null if there is none.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_find_evac_turf()
	var/turf/origin = get_turf(src)
	if(!origin || !is_teleport_allowed(origin.z))
		return null
	var/list/beacon_turfs = list()
	for(var/obj/item/beacon/beacon as anything in GLOB.beacons)
		var/turf/beacon_turf = get_turf(beacon)
		if(!beacon_turf || !is_station_level(beacon_turf.z) || !is_teleport_allowed(beacon_turf.z))
			continue
		beacon_turfs += beacon_turf
	while(length(beacon_turfs))
		var/turf/chosen = pick(beacon_turfs)
		beacon_turfs -= chosen
		var/list/safe_turfs = list()
		for(var/turf/candidate in range(VAZZ_EVAC_BEACON_RADIUS, chosen))
			if(candidate.density || isspaceturf(candidate) || islava(candidate) || ischasm(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE))
				continue
			safe_turfs += candidate
		if(length(safe_turfs))
			return pick(safe_turfs)
	return null

/**
 * Vazz has reached the body: opens the portal.
 *
 * The body is not moved immediately but after VAZZ_EVAC_DELAY, and only if Vazz is still nearby (see vazz_evacuate_body). If no safe destination exists, the rescue task ends and the body stays where it is.
 *
 * Arguments:
 * * body_ref - Weak reference to the body to rescue.
 * * body_uid - The UID used to release the pending rescue claim if the body is deleted before this proc runs.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_begin_evacuation(datum/weakref/body_ref, body_uid)
	var/mob/living/H = body_ref ? body_ref.resolve() : null
	if(!H || !vazz_valid_rescue_body(H) || get_dist(src, H) > VAZZ_RESCUE_DISTANCE)
		rescue_queue -= body_uid
		handled_deaths -= body_uid
		return
	var/turf/destination = vazz_find_evac_turf()
	if(!destination)
		current_task_until = 0
		return
	task_busy_until = world.time + VAZZ_EVAC_DELAY + 10
	walk(src, 0)
	face_atom(H)
	var/turf/origin = get_turf(H)
	new /obj/effect/temp_visual/vazz_evac(origin)
	playsound(origin, 'sound/weapons/resonator_blast.ogg', 50, TRUE)
	addtimer(CALLBACK(src, PROC_REF(vazz_evacuate_body), body_ref, body_uid, destination), VAZZ_EVAC_DELAY)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_evacuate_body(datum/weakref/body_ref, body_uid, turf/destination)
	if(QDELETED(src))
		return
	task_busy_until = 0
	if(stat == DEAD)
		rescue_queue -= body_uid
		handled_deaths -= body_uid
		return
	var/mob/living/H = body_ref ? body_ref.resolve() : null
	if(enraged || !H || !vazz_valid_rescue_body(H))
		rescue_queue -= body_uid
		handled_deaths -= body_uid
		return // The mode changed or the body no longer needs rescue.
	if(target || get_dist(src, H) > VAZZ_RESCUE_DISTANCE + 1)
		vazz_queue_rescue_body(H)
		return // Combat or distance interrupted the evacuation; keep the body queued.
	var/turf/origin = get_turf(H)
	if(!origin || !is_teleport_allowed(origin.z))
		return
	if(!destination || destination.density || isspaceturf(destination) || islava(destination) || ischasm(destination) || destination.is_blocked_turf(exclude_mobs = TRUE))
		destination = vazz_find_evac_turf()
		if(!destination)
			return
	new /obj/effect/temp_visual/vazz_evac(destination)
	H.forceMove(destination)
	if(get_turf(H) != destination)
		return
	// Only a completed transfer consumes the death claim.
	rescue_queue -= body_uid
	playsound(destination, 'sound/weapons/resonator_blast.ogg', 50, TRUE)
	say("Возвращайся домой огузок таким слабакам не место тут")

// --------------------------------------------------------------------------
// Arena lightning (modeled on the staff of storms). Warning -> after VAZZ_THUNDER_DELAY a strike on a cell marked in
// advance. The point does not follow the player. Damage is dealt once per strike; objects are not harmed and there is
// no explosion or fire.
// Schedule: lightning is part of the arena waves. Barrage fire runs without lightning so that the safe lane stays safe.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_thunder_wave(list/arena_targets, count, turf/center)
	if(!center)
		return
	var/token = arena_serial
	var/list/marked = list()
	var/list/strike_turfs = list()
	// First, mark the players' positions.
	for(var/mob/living/victim as anything in vazz_distribute_targets(arena_targets, count))
		var/turf/target_turf = get_turf(victim)
		if(!target_turf || (target_turf in marked))
			continue
		marked += target_turf
		strike_turfs += target_turf
		vazz_announce_target(victim, length(arena_targets))
	// Additional random points over the whole arena area.
	var/extra_count = enraged ? VAZZ_THUNDER_EXTRA_COUNT_ENRAGED : VAZZ_THUNDER_EXTRA_COUNT
	var/list/candidate_turfs = vazz_arena_free_cells(center) - marked
	// Pick different cells, without repeating the previous ones.
	while(extra_count > 0 && length(candidate_turfs))
		var/turf/random_turf = pick(candidate_turfs)
		candidate_turfs -= random_turf
		marked += random_turf
		strike_turfs += random_turf
		extra_count--
	// Forget telegraphs that have already disappeared: the arena is long, and the list would only keep growing.
	for(var/obj/effect/temp_visual/thunderbolt_targeting/old_telegraph as anything in thunder_telegraphs.Copy())
		if(QDELETED(old_telegraph))
			thunder_telegraphs -= old_telegraph
	// Telegraph and delayed strike on every marked cell.
	for(var/turf/strike_turf as anything in strike_turfs)
		var/obj/effect/temp_visual/thunderbolt_targeting/telegraph = new(strike_turf)
		thunder_telegraphs += telegraph
		playsound(strike_turf, 'sound/magic/lightningshock.ogg', 60, TRUE)
		addtimer(CALLBACK(src, PROC_REF(vazz_thunder_strike), strike_turf, token), VAZZ_THUNDER_DELAY)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_thunder_strike(turf/strike_turf, token)
	if(QDELETED(src) || stat == DEAD || token != arena_serial)
		return // the arena has ended or it is already a different one
	new /obj/effect/temp_visual/thunderbolt(strike_turf)
	new /obj/effect/temp_visual/electricity(strike_turf)
	playsound(strike_turf, 'sound/magic/lightningbolt.ogg', 100, TRUE)
	var/list/already_hit = list()
	for(var/mob/living/victim in strike_turf)
		if(victim.stat == DEAD || (victim in already_hit) || !vazz_can_harm(victim))
			continue
		already_hit += victim
		to_chat(victim, span_userdanger("Вас поразила молния!"))
		victim.electrocute_act(vazz_damage(VAZZ_THUNDER_DAMAGE), src, flags = SHOCK_NOGLOVES)

// --------------------------------------------------------------------------
// Poses. Attack poses are states of icons/mob/lavaland/vazz.dmi. If a requested state is missing, Vazz keeps his sprite.
// --------------------------------------------------------------------------

/// Shows an attack pose for the given duration.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pose(state, duration)
	if(duration <= 0)
		return
	var/static/list/known_states
	if(!known_states)
		known_states = icon_states('icons/mob/lavaland/vazz.dmi')
	if(!(state in known_states))
		return
	icon_state = state
	pose_until = world.time + duration
	addtimer(CALLBACK(src, PROC_REF(vazz_pose_expire)), duration)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pose_expire()
	if(QDELETED(src) || stat == DEAD || world.time < pose_until)
		return
	pose_until = 0
	icon_state = icon_living

/// Resets the pose immediately.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pose_clear()
	pose_until = 0
	if(stat != DEAD)
		icon_state = icon_living

/// Resets the task pose, but leaves the combat attack pose alone once a fight has started.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_task_pose_clear()
	if(!target && world.time >= busy_until)
		vazz_pose_clear()

// --------------------------------------------------------------------------
// Flight during the Shadow Bubblegum summon. Vazz creates a blood circle beneath himself and magic lifts him into the air.
// The real mob never leaves its tile or changes its pixel offsets (its health bar and every other mob system stay as they
// are): it is only hidden, and a separate visual object with his flying sprite is animated instead. The ascent, the hover
// and the descent are animate() calls on that object, not frames in the DMI.
// --------------------------------------------------------------------------

/// Vazz's flying double. Not clickable, so every click still reaches the real Vazz.
/obj/effect/vazz_flight
	name = "Вазз"
	icon = 'icons/mob/lavaland/vazz.dmi'
	icon_state = VAZZ_FLIGHT_STATE
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/vazz_flight/Initialize(mapload)
	. = ..()
	// A single chain with no timers. Its first step is the ascent and the first half of the hover; when the chain loops,
	// that pixel_z is already reached, so only the drift and the tilt remain. SINE_EASING with both ends eased keeps it smooth.
	var/easing_type = SINE_EASING | EASE_IN | EASE_OUT
	animate(src, pixel_z = VAZZ_FLIGHT_HEIGHT, transform = hover_pose(VAZZ_FLIGHT_BOB, -VAZZ_FLIGHT_SWAY), time = VAZZ_FLIGHT_STEP_TIME, easing = easing_type, loop = -1)
	animate(transform = hover_pose(-VAZZ_FLIGHT_BOB, VAZZ_FLIGHT_SWAY), time = VAZZ_FLIGHT_STEP_TIME, easing = easing_type)

/// A small vertical drift combined with a tilt, relative to the sprite's own center.
/obj/effect/vazz_flight/proc/hover_pose(bob, sway)
	var/matrix/pose = new
	pose.Turn(sway)
	pose.Translate(0, bob)
	return pose

/// Lowers the double to the ground. The new animation replaces the hover loop and starts from wherever it is.
/obj/effect/vazz_flight/proc/descend()
	animate(src, pixel_z = 0, transform = matrix(), time = VAZZ_FLIGHT_DESCENT_TIME, easing = SINE_EASING | EASE_IN | EASE_OUT)
	QDEL_IN(src, VAZZ_FLIGHT_DESCENT_TIME + 5 SECONDS) // failsafe: the landing normally deletes it first

/// The blood-red magic circle (a pentagram in a ring) under the floating Vazz.
/obj/effect/vazz_flight_circle
	name = "кровавая пентаграмма"
	icon = 'icons/effects/96x96.dmi'
	icon_state = "rune_large"
	layer = SIGIL_LAYER
	pixel_x = -32 // the sprite is 3x3 tiles
	pixel_y = -32
	color = VAZZ_BLOOD_COLOR
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/vazz_flight_circle/Initialize(mapload)
	. = ..()
	// BYOND turns a matrix along the shortest arc, so one full turn is four quarter turns. The circle fades in during the
	// first quarter; on later turns that step only rotates, because the alpha is already reached.
	var/quarter = VAZZ_FLIGHT_CIRCLE_TURN_TIME / 4
	animate(src, alpha = VAZZ_FLIGHT_CIRCLE_ALPHA, transform = matrix(90, MATRIX_ROTATE), time = quarter, loop = -1)
	animate(transform = matrix(180, MATRIX_ROTATE), time = quarter)
	animate(transform = matrix(270, MATRIX_ROTATE), time = quarter)
	animate(transform = matrix(360, MATRIX_ROTATE), time = quarter)

/// Fades the circle out.
/obj/effect/vazz_flight_circle/proc/vanish()
	animate(src, alpha = 0, time = VAZZ_FLIGHT_DESCENT_TIME)
	QDEL_IN(src, VAZZ_FLIGHT_DESCENT_TIME + 5 SECONDS) // failsafe: the landing normally deletes it first

/**
 * Starts the flight: the circle appears under Vazz, fades in and turns, and his double rises above it and hovers.
 *
 * The real mob is hidden and made non-solid for the whole flight (a dedicated trait source) and keeps its tile. If the
 * flying state is missing from vazz.dmi nothing changes: Vazz stays visible and solid. The flight lasts until
 * vazz_summon_animation_end(), which vazz_duo_cleanup() calls on every way out of the final phase.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_summon_animation_start()
	if(summon_animation_active)
		if(!summon_landing)
			return
		vazz_summon_animation_landed() // a flight that is still coming down is finished first
	var/static/list/vazz_states
	if(!vazz_states)
		vazz_states = icon_states('icons/mob/lavaland/vazz.dmi')
	if(!(VAZZ_FLIGHT_STATE in vazz_states))
		return
	var/turf/here = get_turf(src)
	if(!here)
		return
	summon_animation_active = TRUE
	summon_flight_serial++
	summon_saved_alpha = alpha
	summon_flight_circle = new /obj/effect/vazz_flight_circle(here)
	var/obj/effect/vazz_flight/flight = new /obj/effect/vazz_flight(here)
	flight.pixel_x = pixel_x
	flight.pixel_y = pixel_y
	flight.dir = dir
	summon_flight_visual = flight
	alpha = 0
	ADD_TRAIT(src, TRAIT_UNDENSE, VAZZ_SUMMON_TRAIT)
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(vazz_summon_flight_follow))

/**
 * Ends the flight: Vazz comes down, the circle fades, and then the visuals are removed and he is visible and solid again.
 *
 * Safe to call at any time, also when no flight is running or one is already coming down.
 *
 * Arguments:
 * * instant - Skip the descent: for death and deletion, and when a leap that hides Vazz follows at once.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_summon_animation_end(instant = FALSE)
	if(!summon_animation_active)
		return
	if(instant || QDELETED(src) || stat == DEAD || !summon_flight_visual)
		vazz_summon_animation_landed()
		return
	if(summon_landing)
		return
	summon_landing = TRUE
	summon_flight_visual.descend()
	summon_flight_circle?.vanish()
	// Nothing that would hide Vazz again (a leap) may start before he has landed.
	if(busy_until < world.time + VAZZ_FLIGHT_DESCENT_TIME)
		vazz_lock_state(VAZZ_FLIGHT_DESCENT_TIME, VAZZ_FLIGHT_DESCENT_TIME)
	addtimer(CALLBACK(src, PROC_REF(vazz_summon_animation_landed), summon_flight_serial), VAZZ_FLIGHT_DESCENT_TIME)

/// The flight is over: the visuals are removed and Vazz is visible, solid and hittable as before.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_summon_animation_landed(serial)
	if(!summon_animation_active || (serial && serial != summon_flight_serial))
		return
	summon_animation_active = FALSE
	summon_landing = FALSE
	summon_flight_serial++
	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	QDEL_NULL(summon_flight_visual)
	QDEL_NULL(summon_flight_circle)
	REMOVE_TRAIT(src, TRAIT_UNDENSE, VAZZ_SUMMON_TRAIT)
	alpha = summon_saved_alpha

/// The blink that keeps Vazz near the shadow can still move the real mob: the circle and his double move with it.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_summon_flight_follow(atom/movable/source)
	SIGNAL_HANDLER
	var/turf/here = get_turf(src)
	if(!here)
		return
	summon_flight_visual?.forceMove(here)
	summon_flight_circle?.forceMove(here)

// --------------------------------------------------------------------------
// Patrol. While there is no target, Vazz explores the allowed areas. His GPS signal keeps moving (the internal GPS
// follows the mob), the ground shakes, and only then does he appear. During a fight the patrol stays silent and only
// remembers where the target is: if contact is lost, Vazz walks to that point and resumes exploring.
// --------------------------------------------------------------------------

/**
 * Finds the nearest valid player to hunt in hard mode.
 *
 * Looks at living players on this level within VAZZ_PATROL_HUNT_RANGE. Only valid targets count: outside the territory only those who attacked Vazz are valid. Returns the turf of that player, or null.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nearest_player_turf()
	var/turf/best_turf
	var/best_dist = VAZZ_PATROL_HUNT_RANGE
	for(var/mob/living/L as anything in SSmobs.clients_by_zlevel[z])
		if(!isliving(L) || L.stat == DEAD || !vazz_can_harm(L))
			continue
		var/turf/L_turf = get_turf(L)
		if(!L_turf)
			continue
		var/dist = get_dist(src, L_turf)
		if(dist <= best_dist)
			best_dist = dist
			best_turf = L_turf
	return best_turf

/// A heavy step: a sound, camera shake nearby and a rare message farther away.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_tremor()
	playsound(src, 'sound/effects/meteorimpact.ogg', 25, TRUE, 12)
	for(var/mob/M in range(VAZZ_TREMOR_RANGE, src))
		if(!M.client)
			continue
		if(get_dist(src, M) <= VAZZ_TREMOR_CAMERA_RANGE)
			shake_camera(M, 2, 1)
		else if(prob(10))
			to_chat(M, span_notice("Земля под ногами отдаётся глухой дрожью."))

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_task_clear()
	current_task = VAZZ_TASK_IDLE
	current_task_target = null
	current_task_until = 0

/// Resolves the current task target without retaining the mob after it is deleted.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_resolve_task_target()
	if(!current_task_target)
		return null
	return current_task_target.resolve()

// --------------------------------------------------------------------------
// Navigation. Vazz used to walk straight to the goal with walk_to and only looked at the cell in the direction of the goal,
// so he got stuck on any concave obstacle and dug where it gave nothing. Now the whole route is planned
// (A* search over four directions, so as not to depend on diagonal movement rules), and digging is part of the route:
// rock is broken only where there is no other way and only on the route itself. A passage that has already been
// carved becomes an ordinary free cell once the rock is destroyed, so the planner simply walks through it and does not
// widen or duplicate it: the route will not require neighbouring rock for a "second tile".
// --------------------------------------------------------------------------

/// State of an A* search that can be continued on a later tick, see vazz_nav_plan().
/datum/vazz_nav_search
	var/turf/start
	var/turf/goal
	var/limit_territory
	/// Whether the caller permits digging at all.
	var/allow_dig
	var/max_digs
	var/adjacent_goal
	var/area/escape_origin_area
	var/started_at = 0
	var/expanded_total = 0
	var/current_f = 0
	var/dig_limit_hit = FALSE
	var/list/g_cost
	var/list/came_from
	var/list/closed
	/// Turf -> fewest digs it has been expanded with.
	var/list/closed_digs
	var/list/impassable
	var/list/buckets
	// A tile reached with a different dig count is a different search state.
	var/list/state_turfs
	var/list/state_digs

/datum/vazz_nav_search/New(turf/new_start, turf/new_goal, new_limit_territory, new_allow_dig, new_max_digs, new_adjacent_goal, area/new_escape_origin_area)
	start = new_start
	goal = new_goal
	limit_territory = new_limit_territory
	allow_dig = new_allow_dig
	max_digs = new_max_digs
	adjacent_goal = new_adjacent_goal
	escape_origin_area = new_escape_origin_area
	reset()

/// Starts the search from the beginning.
/datum/vazz_nav_search/proc/reset()
	started_at = world.time
	expanded_total = 0
	dig_limit_hit = FALSE
	g_cost = list()
	came_from = list()
	closed = list()
	closed_digs = list()
	impassable = list()
	state_turfs = list()
	state_digs = list()
	var/start_key = "[start.x]:[start.y]:[start.z]:0"
	current_f = (abs(start.x - goal.x) + abs(start.y - goal.y)) * VAZZ_NAV_STEP_COST
	g_cost[start_key] = 0
	state_turfs[start_key] = start
	state_digs[start_key] = 0
	buckets = list()
	buckets.len = current_f + 1
	buckets[current_f + 1] = list(start_key)

/**
 * Returns the cost of entering a cell for the planner; 0 means the cell cannot be entered.
 *
 * Chasms, lava and liquid plasma are always impassable. An open cell costs VAZZ_NAV_STEP_COST and rock costs VAZZ_NAV_DIG_COST and only counts when digging is allowed, the escape dig budget is not used up and vazz_can_crush_rock() accepts it.
 *
 * Arguments:
 * * T - Cell to evaluate.
 * * limit_territory - If TRUE, cells in areas not allowed by vazz_area_allowed() are impassable.
 * * allow_dig - If TRUE, breakable rock may be part of the route.
 * * escape_origin_area - If set, the area restriction of an escape route (vazz_area_escape_passable()) is used instead of limit_territory.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_cost(turf/T, limit_territory, allow_dig, area/escape_origin_area = null)
	if(!T || ischasm(T) || islava(T)) // lava includes liquid plasma
		return 0
	if(nav_blocked[T] > world.time)
		return 0
	if(escape_origin_area)
		if(!vazz_area_escape_passable(T, escape_origin_area))
			return 0
	else if(limit_territory && !vazz_area_allowed(T))
		return 0
	if(T.density)
		if(!allow_dig || (escape_origin_area && nav_escape_dig_count >= VAZZ_ESCAPE_MAX_DIGS) || !vazz_can_crush_rock(T))
			return 0 // wall, unbreakable or dangerous rock, or a structure
		return VAZZ_NAV_DIG_COST
	if(T.is_blocked_turf(exclude_mobs = TRUE))
		return 0
	return VAZZ_NAV_STEP_COST

/**
 * Plans a route to goal with A*. Open cells and rock are searched together: a rock tile costs 1.5 steps, so Vazz digs when that is cheaper than walking around.
 *
 * Returns the list of cells from the current one (first) to the goal, or null. A search that does not fit into the tick budget is kept in nav_search and continued by the next call with the same arguments from the same cell (VAZZ_PLAN_DEFERRED). Running out of VAZZ_NAV_SEARCH_MAX_NODES gives VAZZ_PLAN_LIMIT, which does not prove that there is no route.
 *
 * Arguments:
 * * goal - The turf to reach. Lava and chasms are never a destination.
 * * limit_territory - See vazz_nav_cost().
 * * allow_dig - Whether the route may go through breakable rock.
 * * max_digs - Maximum number of rock cells on the route; a route with more is rejected (VAZZ_PLAN_DIG_LIMIT).
 * * adjacent_goal - If TRUE, reaching a cell next to the goal by a side is enough (used for rescuing a body).
 * * escape_origin_area - See vazz_nav_cost().
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_plan(turf/goal, limit_territory = TRUE, allow_dig = TRUE, max_digs = 99, adjacent_goal = FALSE, area/escape_origin_area = null)
	var/turf/start = get_turf(src)
	if(!start || !goal || start.z != goal.z || (!adjacent_goal && (islava(goal) || ischasm(goal))))
		nav_search = null
		nav_plan_status = VAZZ_PLAN_NO_ROUTE
		return null
	if(nav_plan_nodes_used >= VAZZ_NAV_TICK_BUDGET)
		vazz_nav_defer()
		return null

	var/datum/vazz_nav_search/search = nav_search
	if(!search || search.start != start || search.goal != goal || search.limit_territory != limit_territory || search.allow_dig != allow_dig || search.max_digs != max_digs || search.adjacent_goal != adjacent_goal || search.escape_origin_area != escape_origin_area || world.time - search.started_at > VAZZ_NAV_SEARCH_LIFETIME)
		search = new(start, goal, limit_territory, allow_dig, max_digs, adjacent_goal, escape_origin_area)
		nav_search = search

	var/list/path = vazz_nav_search_slice(search)
	if(nav_plan_status == VAZZ_PLAN_LIMIT && search.expanded_total < VAZZ_NAV_SEARCH_MAX_NODES)
		vazz_nav_defer()
		return null
	nav_search = null
	return path

/// Marks the search as unfinished and pulls the next patrol tick forward. There is only one timer chain, so portions never overlap.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_defer()
	nav_plan_status = VAZZ_PLAN_DEFERRED
	deltimer(patrol_timer)
	patrol_timer = addtimer(CALLBACK(src, PROC_REF(vazz_patrol_tick)), VAZZ_NAV_RESUME_DELAY, TIMER_STOPPABLE)

/// Runs one budgeted portion of the current A* stage and stores the outcome in nav_plan_status.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_search_slice(datum/vazz_nav_search/search)
	var/node_limit = min(VAZZ_NAV_MAX_NODES, VAZZ_NAV_TICK_BUDGET - nav_plan_nodes_used, VAZZ_NAV_SEARCH_MAX_NODES - search.expanded_total)
	if(node_limit <= 0)
		nav_plan_status = VAZZ_PLAN_LIMIT
		return null

	var/turf/goal = search.goal
	var/limit_territory = search.limit_territory
	var/allow_dig = search.allow_dig
	var/max_digs = search.max_digs
	var/adjacent_goal = search.adjacent_goal
	var/area/escape_origin_area = search.escape_origin_area
	var/list/g_cost = search.g_cost
	var/list/came_from = search.came_from
	var/list/closed = search.closed
	var/list/closed_digs = search.closed_digs
	var/list/impassable = search.impassable
	var/list/buckets = search.buckets
	var/list/state_turfs = search.state_turfs
	var/list/state_digs = search.state_digs
	var/current_f = search.current_f

	var/expanded = 0
	var/found = FALSE
	var/turf/end_node
	var/end_key
	var/dig_limit_hit = search.dig_limit_hit
	var/exhausted = FALSE // the queue ran dry: everything reachable has been searched

	while(expanded < node_limit && !found)
		var/current_key
		while(current_f < length(buckets))
			var/list/bucket = buckets[current_f + 1]
			if(length(bucket))
				current_key = bucket[length(bucket)]
				bucket.Cut(length(bucket))
				break
			current_f++
		if(!current_key)
			exhausted = TRUE
			break
		if(closed[current_key])
			continue

		closed[current_key] = TRUE
		var/turf/node = state_turfs[current_key]
		var/current_digs = state_digs[current_key]
		// The same tile was already expanded with no more digs at no greater cost: this state cannot do better.
		if(!isnull(closed_digs[node]) && closed_digs[node] <= current_digs)
			continue
		closed_digs[node] = current_digs
		expanded++

		// For a rescue it is enough to reach a cell adjacent by a side.
		if(node == goal || (adjacent_goal && abs(node.x - goal.x) + abs(node.y - goal.y) <= 1))
			found = TRUE
			end_node = node
			end_key = current_key
			break

		for(var/step_dir in GLOB.cardinal)
			var/turf/next = get_step(node, step_dir)
			if(!next || impassable[next])
				continue

			var/step_cost = vazz_nav_cost(next, limit_territory, allow_dig, escape_origin_area)
			if(!step_cost)
				// An occupied goal may still be entered, but never a wall, a chasm or lava.
				if(next != goal || next.density || ischasm(next) || islava(next))
					impassable[next] = TRUE
					continue
				step_cost = VAZZ_NAV_STEP_COST

			var/new_digs = current_digs + (next.density && !ischasm(next) ? 1 : 0)
			if(new_digs > max_digs)
				dig_limit_hit = TRUE
				continue
			var/next_key = "[next.x]:[next.y]:[next.z]:[new_digs]"
			if(closed[next_key] || (!isnull(closed_digs[next]) && closed_digs[next] <= new_digs))
				continue

			var/new_g = g_cost[current_key] + step_cost
			var/old_g = g_cost[next_key]
			if(!isnull(old_g) && old_g <= new_g)
				continue

			g_cost[next_key] = new_g
			came_from[next_key] = current_key
			state_turfs[next_key] = next
			state_digs[next_key] = new_digs

			var/f = max(new_g + (abs(next.x - goal.x) + abs(next.y - goal.y)) * VAZZ_NAV_STEP_COST, current_f)
			if(length(buckets) < f + 1)
				buckets.len = f + 1

			var/list/target_bucket = buckets[f + 1]
			if(!target_bucket)
				target_bucket = list()
				buckets[f + 1] = target_bucket
			target_bucket += next_key

	nav_plan_nodes_used += expanded
	search.expanded_total += expanded
	search.current_f = current_f
	search.dig_limit_hit = dig_limit_hit
	if(!found || !end_node)
		// Only a full search proves unreachability; running out of the node limit does not.
		nav_plan_status = exhausted ? (dig_limit_hit ? VAZZ_PLAN_DIG_LIMIT : VAZZ_PLAN_NO_ROUTE) : VAZZ_PLAN_LIMIT
		return null

	// Linear time: collect the path from the end to the start, then reverse it (Insert(1) shifts the whole list every time).
	var/list/reversed_path = list()
	var/back_key = end_key
	while(back_key)
		reversed_path += state_turfs[back_key]
		back_key = came_from[back_key]
	var/list/path = list()
	for(var/i = length(reversed_path), i >= 1, i--)
		path += reversed_path[i]

	nav_plan_status = VAZZ_PLAN_FOUND
	return path

/// Resets the state of the emergency direct passage when the goal changes or after a successful path search.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_fallback_clear()
	nav_fallback_started_at = 0
	nav_fallback_rock_keys.Cut()

/**
 * A limited direct walk toward the goal when the regular A* found no route.
 *
 * After VAZZ_NAV_FALLBACK_DELAY of failed navigation it moves along the Manhattan direction toward the goal and digs only ordinary mineral rock (at most VAZZ_NAV_FALLBACK_MAX_DIGS different cells, VAZZ_NAV_FALLBACK_TIMEOUT in total). It does not cross chasms, lava, buildings or other impassable cells. Returns FALSE when the attempt is over; a failed attempt starts the VAZZ_NAV_FALLBACK_COOLDOWN.
 *
 * Arguments:
 * * here - The turf Vazz currently stands on.
 * * goal - The turf to reach.
 * * allow_dig - Whether rock may be dug.
 * * limit_territory - See vazz_nav_cost().
 * * adjacent_goal - If TRUE, reaching a cell next to the goal is enough.
 * * escape_origin_area - See vazz_nav_cost().
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_fallback_walk(turf/here, turf/goal, allow_dig, limit_territory, adjacent_goal, area/escape_origin_area = null)
	if(!here || !goal || here.z != goal.z)
		return FALSE
	var/distance = abs(here.x - goal.x) + abs(here.y - goal.y)
	if(adjacent_goal && distance <= 1)
		vazz_nav_fallback_clear()
		return TRUE
	if(!nav_fallback_started_at)
		if(world.time < nav_fallback_cooldown_until)
			return FALSE // the recent emergency passage did not help: do not start another one, the goal will be dropped
		nav_fallback_started_at = world.time
		return TRUE
	if(world.time - nav_fallback_started_at < VAZZ_NAV_FALLBACK_DELAY)
		return TRUE
	if(world.time - nav_fallback_started_at >= VAZZ_NAV_FALLBACK_DELAY + VAZZ_NAV_FALLBACK_TIMEOUT)
		nav_fallback_cooldown_until = world.time + VAZZ_NAV_FALLBACK_COOLDOWN
		vazz_nav_fallback_clear()
		return FALSE

	var/x_distance = abs(goal.x - here.x)
	var/y_distance = abs(goal.y - here.y)
	var/list/step_dirs = list()
	if(x_distance >= y_distance)
		if(goal.x > here.x)
			step_dirs += EAST
		else if(goal.x < here.x)
			step_dirs += WEST
		if(goal.y > here.y)
			step_dirs += NORTH
		else if(goal.y < here.y)
			step_dirs += SOUTH
	else
		if(goal.y > here.y)
			step_dirs += NORTH
		else if(goal.y < here.y)
			step_dirs += SOUTH
		if(goal.x > here.x)
			step_dirs += EAST
		else if(goal.x < here.x)
			step_dirs += WEST

	var/dig_limit_hit = FALSE
	for(var/step_dir in step_dirs)
		var/turf/next = get_step(here, step_dir)
		if(!next || ischasm(next) || islava(next) || !vazz_nav_cost(next, limit_territory, allow_dig, escape_origin_area))
			continue
		if(next.density)
			if(!allow_dig || !vazz_can_crush_rock(next))
				continue
			var/rock_key = vazz_rock_key(next)
			if(!(rock_key in nav_fallback_rock_keys))
				if(length(nav_fallback_rock_keys) >= VAZZ_NAV_FALLBACK_MAX_DIGS)
					dig_limit_hit = TRUE
					continue // the other direction may be open
				nav_fallback_rock_keys += rock_key
			if(!vazz_crusher_ready())
				return TRUE
			INVOKE_ASYNC(src, PROC_REF(vazz_crush_rock), next)
			return TRUE
		walk_to(src, next, 0, move_to_delay)
		return TRUE
	if(dig_limit_hit)
		nav_fallback_cooldown_until = world.time + VAZZ_NAV_FALLBACK_COOLDOWN
		vazz_nav_fallback_clear()
	return FALSE

/**
 * Makes one navigation step toward goal.
 *
 * Returns FALSE if the goal is unreachable (no route, too much digging, repeated getting stuck on one path, or the goal takes too long); the caller then picks another goal. Returns TRUE while Vazz walks, digs or waits for the crusher to reload. A working path is reused until it is lost or blocked on the nearest cells; a new search happens only when the goal changes, the path is lost or blocked, or after digging.
 *
 * Arguments:
 * * here - The turf Vazz currently stands on.
 * * goal - The turf to reach.
 * * allow_dig - Whether rock may be dug.
 * * max_digs - Maximum number of rock cells on the route.
 * * limit_territory - See vazz_nav_cost().
 * * adjacent_goal - If TRUE, reaching a cell next to the goal is enough.
 * * escape_origin_area - If set, Vazz follows an escape route found by vazz_return_to_territory().
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_walk(turf/here, turf/goal, allow_dig, max_digs, limit_territory = TRUE, adjacent_goal = FALSE, area/escape_origin_area = null)
	if(here == goal)
		vazz_nav_fallback_clear()
		return TRUE
	if(nav_goal != goal || nav_adjacent_goal != adjacent_goal || nav_escape_origin_area != escape_origin_area)
		nav_goal_since = world.time
		vazz_nav_fallback_clear()
	else if(world.time - nav_goal_since > (escape_origin_area ? VAZZ_ESCAPE_GOAL_TIMEOUT : VAZZ_NAV_GOAL_TIMEOUT))
		return FALSE
	// Progress: if Vazz moved, good; if not, he is stuck (the cell ahead turned out to be impassable).
	if(patrol_last_pos && here == patrol_last_pos)
		patrol_stuck++
	else
		patrol_stuck = 0
		nav_stuck_events = 0
		if(patrol_last_pos)
			vazz_tremor()
	patrol_last_pos = here
	if(patrol_stuck >= VAZZ_PATROL_STUCK_LIMIT)
		patrol_stuck = 0
		nav_stuck_events++
		vazz_nav_note_stuck(here)
		nav_path = null
		nav_replan_at = 0 // the cell is closed: the path can be rebuilt right away
		if(nav_stuck_events >= VAZZ_NAV_STUCK_EVENTS)
			nav_stuck_events = 0
			nav_replan_at = world.time + VAZZ_NAV_REPLAN_TIME
			if(!nav_fallback_started_at)
				nav_fallback_started_at = world.time
			return vazz_nav_fallback_walk(here, goal, allow_dig, limit_territory, adjacent_goal, escape_origin_area)
	var/path_index = length(nav_path) ? nav_path.Find(here) : 0
	var/same_goal = (nav_goal == goal && nav_escape_origin_area == escape_origin_area)
	if(!length(nav_path) && same_goal && world.time < nav_replan_at)
		// The path was recently not found: the same request is not repeated, the emergency passage works instead.
		return vazz_nav_fallback_walk(here, goal, allow_dig, limit_territory, adjacent_goal, escape_origin_area)
	// A working path is reused as long as it is not lost and not blocked on the nearest cells.
	var/needs_replan = (!same_goal || !path_index)
	if(!needs_replan && !escape_origin_area)
		needs_replan = vazz_nav_path_blocked(path_index, allow_dig)
	if(needs_replan)
		// The search for a way out stays incremental: a lost path is handed over to vazz_return_to_territory().
		if(escape_origin_area)
			return FALSE
		nav_path = vazz_nav_plan(goal, limit_territory, allow_dig, max_digs, adjacent_goal, null)
		nav_goal = goal
		nav_adjacent_goal = adjacent_goal
		nav_escape_origin_area = null
		if(nav_plan_status == VAZZ_PLAN_DEFERRED)
			nav_replan_at = 0
			// Stand still so the search can resume from the same cell; waiting is not being stuck.
			walk(src, 0)
			patrol_last_pos = null
			patrol_stuck = 0
			return TRUE // the search continues in the next tick
		nav_replan_at = world.time + VAZZ_NAV_REPLAN_TIME
		if(!nav_path)
			if(nav_plan_status == VAZZ_PLAN_NO_ROUTE)
				return FALSE // everything reachable has been searched: the goal is physically unreachable, an emergency passage is pointless
			if(!nav_fallback_started_at)
				nav_fallback_started_at = world.time
			return vazz_nav_fallback_walk(here, goal, allow_dig, limit_territory, adjacent_goal, escape_origin_area)
		vazz_nav_fallback_clear()
		path_index = 1
	if(!length(nav_path))
		return vazz_nav_fallback_walk(here, goal, allow_dig, limit_territory, adjacent_goal, escape_origin_area)
	var/list/remaining = nav_path.Copy(path_index + 1)
	if(!length(remaining))
		return TRUE
	var/turf/first = remaining[1]
	if(first.density && !ischasm(first))
		// Rock on the path. A turf is replaced when destroyed, so the cell is fetched again by its coordinates.
		var/turf/live_first = locate(first.x, first.y, first.z)
		patrol_last_pos = null
		patrol_stuck = 0
		if(!live_first || !live_first.density)
			nav_path = null
			nav_replan_at = 0
			return TRUE
		if(escape_origin_area && nav_escape_dig_count >= VAZZ_ESCAPE_MAX_DIGS)
			return FALSE // the digging limit of this escape attempt is used up
		if(!vazz_crusher_ready())
			return TRUE // waiting for the reload
		INVOKE_ASYNC(src, PROC_REF(vazz_crush_rock), live_first)
		return TRUE
	// Occupied fauna tiles are handled by the stuck-tile replanner; they are not swatted or attacked.
	// Walk in a straight line to the nearest turn or rock (walk_to is reliable on straight segments).
	var/turf/waypoint = first
	var/move_dir = get_dir(here, first)
	var/limit = min(length(remaining), VAZZ_NAV_LOOKAHEAD)
	for(var/i in 2 to limit)
		var/turf/candidate = remaining[i]
		var/turf/previous = remaining[i - 1]
		if((candidate.density && !ischasm(candidate)) || get_dir(previous, candidate) != move_dir)
			break
		waypoint = candidate
	walk_to(src, waypoint, 0, move_to_delay)
	return TRUE

/// Whether the working path is blocked on the nearest cells (an obstacle appeared or the cell was closed): a new search is needed then.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_path_blocked(path_index, allow_dig)
	var/last = min(length(nav_path), path_index + VAZZ_NAV_LOOKAHEAD)
	for(var/i in path_index + 1 to last)
		var/turf/step_turf = nav_path[i]
		if(nav_blocked[step_turf] > world.time || islava(step_turf) || ischasm(step_turf))
			return TRUE
		if(step_turf.density)
			if(!allow_dig || !vazz_can_crush_rock(step_turf))
				return TRUE
		else if(step_turf.is_blocked_turf(exclude_mobs = TRUE))
			return TRUE
	return FALSE

/**
 * Vazz did not move: the cell in front of him turned out to be impassable.
 *
 * The cell is closed temporarily and the planner chooses another route.
 *
 * Arguments:
 * * here - The turf Vazz currently stands on.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_note_stuck(turf/here)
	var/path_index = length(nav_path) ? nav_path.Find(here) : 0
	if(!path_index || path_index >= length(nav_path))
		return
	var/turf/next = nav_path[path_index + 1]
	if(next.density && !ischasm(next))
		return
	if(length(nav_blocked) > 60)
		nav_blocked.Cut(1, 21)
	for(var/mob/living/L in next)
		if(L.stat != DEAD && !L.client && !L.mind && !ismegafauna(L) && vazz_is_plain_fauna(L))
			nav_blocked[next] = world.time + VAZZ_NAV_REPLAN_TIME
			return // A living fauna occupant is a short-lived navigation obstacle, not a combat target.
	nav_blocked[next] = world.time + VAZZ_NAV_BLOCK_TIME

/**
 * Fight: Vazz stands still although the target is far away (he ran into rock).
 *
 * Clears rock on the way to the target, but only if it is directly in front of him. Outside a fight vazz_nav_walk() does this.
 *
 * Arguments:
 * * here - The turf Vazz currently stands on.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_combat_unstick(turf/here)
	var/turf/goal = get_turf(target)
	if(!goal || final_active || get_dist(here, goal) <= 2)
		combat_stuck = 0
		return
	if(patrol_last_pos && here == patrol_last_pos)
		combat_stuck++
	else
		combat_stuck = 0
	patrol_last_pos = here
	if(combat_stuck < VAZZ_PATROL_STUCK_LIMIT)
		return
	combat_stuck = 0
	if(!vazz_crusher_ready())
		return
	var/list/path = vazz_nav_plan(goal, FALSE, TRUE, VAZZ_NAV_MAX_DIGS_RESCUE)
	if(nav_plan_status == VAZZ_PLAN_DEFERRED)
		combat_stuck = VAZZ_PATROL_STUCK_LIMIT - 1 // continue on the next tick
		return
	if(length(path) < 2)
		return
	var/turf/first = path[2]
	if(first.density && !ischasm(first))
		INVOKE_ASYNC(src, PROC_REF(vazz_crush_rock), first)
		return
	// Follow the open route as far as its first turn or rock.
	var/turf/waypoint = first
	var/move_dir = get_dir(here, first)
	for(var/i in 3 to min(length(path), VAZZ_NAV_LOOKAHEAD))
		var/turf/candidate = path[i]
		if((candidate.density && !ischasm(candidate)) || get_dir(path[i - 1], candidate) != move_dir)
			break
		waypoint = candidate
	walk_to(src, waypoint, 0, move_to_delay)

// --------------------------------------------------------------------------
// Exploring the territory. There is no fixed route: a goal is chosen anew from random cells around, preferring
// rarely visited locations, with no U-turns and no recently used places. Unreachable goals are discarded for a while.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_cell_key(turf/T)
	return "[round(T.x / VAZZ_EXPLORE_CELL)]:[round(T.y / VAZZ_EXPLORE_CELL)]"

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_mark_visited(turf/T)
	explore_visited[vazz_cell_key(T)] = world.time
	if(length(explore_visited) > 300)
		explore_visited.Cut(1, 51)

/// A new exploration goal among the allowed areas; the path is checked right away.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pick_explore_goal(turf/here)
	var/list/scored = list()
	nav_plan_status = VAZZ_PLAN_FOUND
	for(var/i in 1 to VAZZ_EXPLORE_CANDIDATES)
		var/turf/candidate = locate(here.x + rand(-VAZZ_EXPLORE_RADIUS, VAZZ_EXPLORE_RADIUS), here.y + rand(-VAZZ_EXPLORE_RADIUS, VAZZ_EXPLORE_RADIUS), here.z)
		if(!candidate || candidate.density || candidate.is_blocked_turf(exclude_mobs = TRUE) || !vazz_area_allowed(candidate))
			continue
		if(ischasm(candidate) || islava(candidate))
			continue
		var/dist = get_dist(here, candidate)
		if(dist < VAZZ_EXPLORE_MIN_DISTANCE)
			continue
		var/cell = vazz_cell_key(candidate)
		if((cell in explore_recent) || nav_bad_goals[vazz_rock_key(candidate)] > world.time)
			continue
		var/last_visit = explore_visited[cell]
		var/novelty = isnull(last_visit) ? 600 : min(600, round((world.time - last_visit) / 10))
		var/score = novelty - dist / 2 + rand(0, 40)
		var/delta = abs(get_angle(here, candidate) - explore_heading)
		if(delta > 180)
			delta = 360 - delta
		if(delta > 140)
			score -= 80 // do not turn back
		scored[candidate] = score
	// A suspended search for an exploration goal is finished before another goal is tried.
	var/turf/pending_goal
	if(nav_search && nav_search.start == here && nav_search.limit_territory && nav_search.max_digs == VAZZ_NAV_MAX_DIGS_EXPLORE)
		pending_goal = nav_search.goal
		scored[pending_goal] = INFINITY
	for(var/attempt in 1 to VAZZ_EXPLORE_PLAN_ATTEMPTS)
		var/turf/best
		var/best_score = -INFINITY
		for(var/turf/candidate as anything in scored)
			if(scored[candidate] > best_score)
				best = candidate
				best_score = scored[candidate]
		if(!best)
			return null
		scored -= best
		var/list/path = vazz_nav_plan(best, TRUE, TRUE, VAZZ_NAV_MAX_DIGS_EXPLORE)
		if(nav_plan_status == VAZZ_PLAN_DEFERRED)
			return null // tick budget exhausted: the goal is not at fault, continue in the next tick
		if(path)
			nav_isolated_count = 0
			nav_path = path
			nav_goal = best
			nav_goal_since = world.time
			nav_replan_at = world.time + VAZZ_NAV_REPLAN_TIME
			explore_heading = get_angle(here, best)
			explore_recent += vazz_cell_key(best)
			if(length(explore_recent) > VAZZ_EXPLORE_RECENT)
				explore_recent.Cut(1, 2)
			return best
		nav_bad_goals[vazz_rock_key(best)] = world.time + VAZZ_NAV_BAD_GOAL_TIME
		if(length(nav_bad_goals) > 60)
			nav_bad_goals.Cut(1, 21)
		// Isolation is proven only by a full search of the reachable area. The node limit or the digging limit does not prove it.
		if(nav_plan_status == VAZZ_PLAN_NO_ROUTE)
			nav_isolated_count++
		else
			nav_isolated_count = 0
		if(nav_isolated_count >= VAZZ_NAV_ISOLATED_CONFIRM)
			nav_isolated_count = 0
			nav_isolated_until = world.time + VAZZ_NAV_ISOLATED_WAIT
			return null
		if(best == pending_goal)
			return null // pause like after any failed pick instead of starting another long search at once
	return null

/// The next patrol goal: in hard mode sometimes the nearest valid player, otherwise a new area to explore.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_next_patrol_destination(turf/here)
	if(enraged && nav_plan_status != VAZZ_PLAN_DEFERRED && prob(VAZZ_PATROL_HUNT_CHANCE))
		var/turf/hunt_turf = vazz_nearest_player_turf()
		if(hunt_turf)
			return hunt_turf
	return vazz_pick_explore_goal(here)

/// Releases the state of the incremental search for a way out.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_escape_search_clear()
	nav_escape_search_active = FALSE
	nav_escape_search_start = null
	nav_escape_search_costs = null
	nav_escape_search_parents = null
	nav_escape_search_buckets = null
	nav_escape_search_current_cost = 0

/// The planner forgets unreachable goals, closed cells and the conclusion "cannot cross a chasm": stale memory could otherwise
/// close every goal at once and Vazz would stand still forever.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_nav_reset_memory()
	nav_blocked.Cut()
	nav_bad_goals.Cut()
	explore_recent.Cut()
	explore_fails = 0
	nav_search = null

/**
 * Vazz is in a forbidden area without a fight: searches incrementally for the nearest way out.
 *
 * At most VAZZ_ESCAPE_NODES_PER_TICK cells are processed per call, so a full A* over the level never blocks a server tick. The search is a Dijkstra that stops at the first reachable allowed cell; the areas allowed by vazz_area_escape_passable() may be crossed and rock may be dug through. One attempt may dig at most VAZZ_ESCAPE_MAX_DIGS cells. When the dig budget is used up Vazz pauses briefly and continues with a fresh budget (cells already dug stay open). When the session time (VAZZ_ESCAPE_SESSION_TIMEOUT) or the number of "no route" results (VAZZ_ESCAPE_NO_ROUTE_LIMIT) is exhausted, Vazz waits for a limited time and then tries again.
 *
 * Arguments:
 * * here - The turf Vazz currently stands on.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_return_to_territory(turf/here)
	if(!nav_escape_origin_area)
		nav_escape_origin_area = get_area(here)
		nav_escape_session_started_at = world.time
		nav_escape_dig_count = 0
		nav_escape_no_route_count = 0
		nav_escape_abandoned = FALSE
		vazz_escape_search_clear()
		patrol_destination = null
		nav_path = null
		nav_goal = null
		patrol_last_pos = null
		patrol_stuck = 0
		walk(src, 0)
	var/area/escape_origin_area = nav_escape_origin_area
	if(nav_escape_abandoned)
		if(world.time < nav_escape_retry_at)
			return
		// The limited wait is over: one new attempt with a clean budget.
		nav_escape_abandoned = FALSE
		nav_escape_session_started_at = world.time
		nav_escape_dig_count = 0
		nav_escape_no_route_count = 0
	if(world.time - nav_escape_session_started_at >= VAZZ_ESCAPE_SESSION_TIMEOUT)
		nav_escape_abandoned = TRUE
		nav_escape_retry_at = world.time + VAZZ_ESCAPE_ABANDON_WAIT
		patrol_destination = null
		nav_path = null
		nav_goal = null
		vazz_escape_search_clear()
		walk(src, 0)
		return

	// A way out has already been found: keep following the ready path without periodic full replanning.
	if(patrol_destination && vazz_area_allowed(patrol_destination))
		if(!vazz_nav_walk(here, patrol_destination, TRUE, INFINITY, FALSE, FALSE, escape_origin_area))
			patrol_destination = null
			nav_path = null
			nav_goal = null
			patrol_last_pos = null
			vazz_escape_search_clear()
			nav_escape_retry_at = world.time + VAZZ_ESCAPE_TICK
		return

	if(world.time < nav_escape_retry_at)
		return

	// Start one search from the current position. Dijkstra stops at the first reachable allowed cell; it does not
	// iterate over radii and does not run A* for eight goals.
	if(!nav_escape_search_active || nav_escape_search_start != here)
		vazz_escape_search_clear()
		nav_escape_search_active = TRUE
		nav_escape_search_start = here
		nav_escape_search_costs = list()
		nav_escape_search_parents = list()
		nav_escape_search_buckets = list(list(here)) // bucket 1 (cost 0) is created immediately: indexing an empty list is invalid
		nav_escape_search_current_cost = 0
		nav_escape_search_costs[here] = 0

	var/processed = 0
	var/turf/exit_turf
	var/search_exhausted = FALSE
	while(processed < VAZZ_ESCAPE_NODES_PER_TICK)
		var/turf/node
		while(nav_escape_search_current_cost < length(nav_escape_search_buckets))
			var/list/current_bucket = nav_escape_search_buckets[nav_escape_search_current_cost + 1]
			if(current_bucket && length(current_bucket))
				node = current_bucket[length(current_bucket)]
				current_bucket.Cut(length(current_bucket))
				break
			nav_escape_search_current_cost++
		if(!node)
			search_exhausted = TRUE
			break
		// Count every queue entry, even a stale one: the budget strictly limits the work per tick.
		processed++
		// A bucket may keep stale entries after a cell's cost has been improved.
		if(nav_escape_search_costs[node] != nav_escape_search_current_cost)
			continue
		// A negative cost marks a closed node and replaces a separate closed list.
		nav_escape_search_costs[node] = -1

		if(node != nav_escape_search_start && vazz_area_allowed(node))
			exit_turf = node
			break

		for(var/step_dir in GLOB.cardinal)
			var/turf/next = get_step(node, step_dir)
			if(!next)
				continue
			var/old_cost = nav_escape_search_costs[next]
			if(!isnull(old_cost) && old_cost < 0)
				continue // closed or impassable: already checked
			var/step_cost = vazz_nav_cost(next, FALSE, TRUE, escape_origin_area)
			if(!step_cost)
				nav_escape_search_costs[next] = -1 // an impassable cell is checked only once per search
				continue
			var/new_cost = nav_escape_search_current_cost + step_cost
			if(!isnull(old_cost) && old_cost <= new_cost)
				continue
			nav_escape_search_costs[next] = new_cost
			nav_escape_search_parents[next] = node
			if(length(nav_escape_search_buckets) < new_cost + 1)
				nav_escape_search_buckets.len = new_cost + 1
			var/list/next_bucket = nav_escape_search_buckets[new_cost + 1]
			if(!next_bucket)
				next_bucket = list()
				nav_escape_search_buckets[new_cost + 1] = next_bucket
			next_bucket += next

	if(exit_turf)
		// Rebuild the path in linear time: first from the exit to the start, then reverse it.
		var/list/reversed_path = list()
		var/turf/back = exit_turf
		while(back)
			reversed_path += back
			back = nav_escape_search_parents[back]
		var/list/path = list()
		for(var/i = length(reversed_path), i >= 1, i--)
			path += reversed_path[i]
		patrol_destination = exit_turf
		nav_escape_no_route_count = 0
		nav_path = path
		nav_goal = exit_turf
		nav_escape_origin_area = escape_origin_area
		nav_adjacent_goal = FALSE
		nav_goal_since = world.time
		nav_replan_at = world.time + VAZZ_NAV_REPLAN_TIME
		vazz_escape_search_clear()
		if(!vazz_nav_walk(here, patrol_destination, TRUE, INFINITY, FALSE, FALSE, escape_origin_area))
			patrol_destination = null
			nav_path = null
			nav_goal = null
			nav_escape_retry_at = world.time + VAZZ_ESCAPE_TICK
		return

	if(search_exhausted)
		// The map has no reachable exit through the allowed intermediate areas.
		// Make a few repeated checks with a pause, then stop the useless search.
		vazz_escape_search_clear()
		if(nav_escape_dig_count >= VAZZ_ESCAPE_MAX_DIGS)
			// The dig budget of this attempt is used up: pause briefly, then continue with a fresh budget (dug cells stay open).
			nav_escape_abandoned = TRUE
			nav_escape_retry_at = world.time + VAZZ_ESCAPE_RETRY_DELAY
			return
		nav_escape_no_route_count++
		if(nav_escape_no_route_count >= VAZZ_ESCAPE_NO_ROUTE_LIMIT)
			nav_escape_abandoned = TRUE
			nav_escape_retry_at = world.time + VAZZ_ESCAPE_ABANDON_WAIT
			return
		nav_escape_retry_at = world.time + VAZZ_ESCAPE_RETRY_DELAY

/// On the station without a valid target Vazz does not patrol: he only wanders unhurriedly nearby. A valid target (a recorded attacker, or anyone eligible when station pacifism is off) is fought through the normal combat code.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_station_wander(turf/here)
	if(world.time < patrol_pause_until)
		return
	patrol_pause_until = world.time + rand(VAZZ_PATROL_PAUSE_MIN, VAZZ_PATROL_PAUSE_MAX)
	for(var/attempt in 1 to 6)
		var/turf/T = locate(here.x + rand(-VAZZ_STATION_WANDER_RADIUS, VAZZ_STATION_WANDER_RADIUS), here.y + rand(-VAZZ_STATION_WANDER_RADIUS, VAZZ_STATION_WANDER_RADIUS), here.z)
		if(!T || T.density || isspaceturf(T) || T.is_blocked_turf(exclude_mobs = TRUE))
			continue
		walk_to(src, T, 0, move_to_delay)
		return

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_patrol_tick()
	if(QDELETED(src) || stat == DEAD)
		return
	var/next_patrol_tick = (nav_escape_origin_area && !nav_escape_abandoned) ? VAZZ_ESCAPE_TICK : VAZZ_PATROL_TICK
	patrol_timer = addtimer(CALLBACK(src, PROC_REF(vazz_patrol_tick)), next_patrol_tick, TIMER_STOPPABLE)
	nav_plan_nodes_used = 0
	// The patrol never interferes with combat, attacks, the arena or teleports: in any of these states it simply stays silent.
	if(!patrol_enabled || client || world.time < busy_until || world.time < arena_shield_until || world.time < task_busy_until)
		return
	var/turf/here = get_turf(src)
	if(!here)
		return
	if(!target && !client && combat_resume_until > world.time)
		if(vazz_reacquire_nearby_target())
			patrol_destination = null
			nav_path = null
			nav_goal = null
		return // Keep combat priority during a brief target handoff; do not wander or start a task.
	if(!target && combat_resume_until)
		combat_resume_until = 0
	if(vazz_on_station() && (!target || !vazz_target_ok(target)))
		if(target)
			vazz_lose_target()
		vazz_station_wander(here)
		return
	vazz_mark_visited(here)
	if(target)
		if(!vazz_target_ok(target))
			vazz_lose_target() // the target became invalid (territory border, neutrality); otherwise the patrol would stay silent forever
			return
		// A fight is under way: remember where the target is (if that is inside the territory). If he loses it, he walks to that point.
		var/turf/seen_turf = get_turf(target)
		if(seen_turf && vazz_area_allowed(seen_turf))
			patrol_destination = seen_turf
		nav_path = null
		vazz_task_clear()
		vazz_combat_unstick(here)
		return
	if(final_active)
		return // The target is only lost for a moment during the final phase: no exploring, tasks or return trips.
	combat_stuck = 0
	if(world.time < patrol_pause_until || world.time < nav_isolated_until)
		return
	// Outside the territory or outside his own area without a fight: return.
	if(!vazz_area_allowed(here))
		vazz_return_to_territory(here)
		return
	if(nav_escape_origin_area)
		vazz_escape_search_clear()
		nav_escape_origin_area = null
		nav_escape_retry_at = 0
		nav_escape_session_started_at = 0
		nav_escape_dig_count = 0
		nav_escape_no_route_count = 0
		nav_escape_abandoned = FALSE
		patrol_destination = null
		nav_path = null
		nav_goal = null
		patrol_last_pos = null
		patrol_stuck = 0

	// A task with a target: rescuing a dead player or feeding.
	var/mob/living/task_mob = vazz_resolve_task_target()
	if(current_task_target && (!task_mob || !vazz_task_target_valid() || world.time > current_task_until))
		vazz_task_clear()
		task_mob = null
	if(!task_mob && world.time >= next_task_scan)
		next_task_scan = world.time + VAZZ_TASK_SCAN_INTERVAL
		vazz_pick_task()
		task_mob = vazz_resolve_task_target()
	if(task_mob)
		var/turf/task_turf = get_turf(task_mob)
		if(!task_turf)
			vazz_task_clear()
			return
		var/rescue_task = (current_task == VAZZ_TASK_RESCUE)
		// The portal opens only when Vazz has actually reached the body.
		if(rescue_task ? (abs(here.x - task_turf.x) + abs(here.y - task_turf.y) <= VAZZ_RESCUE_DISTANCE) : get_dist(here, task_turf) <= 1)
			vazz_task_clear()
			walk(src, 0)
			if(rescue_task)
				INVOKE_ASYNC(src, PROC_REF(vazz_begin_evacuation), WEAKREF(task_mob), task_mob.UID())
			else
				INVOKE_ASYNC(src, PROC_REF(vazz_feed), WEAKREF(task_mob))
			return
		if(!vazz_nav_walk(here, task_turf, rescue_task, rescue_task ? VAZZ_NAV_MAX_DIGS_RESCUE : 0, TRUE, rescue_task))
			nav_bad_goals[vazz_rock_key(task_turf)] = world.time + (rescue_task ? VAZZ_RESCUE_RETRY_DELAY : VAZZ_NAV_BAD_GOAL_TIME)
			if(rescue_task)
				// Rebuild the route after the short retry delay; do not retain an expired rescue navigation goal.
				nav_path = null
				nav_goal = null
				nav_goal_since = 0
				nav_replan_at = 0
				patrol_last_pos = null
				patrol_stuck = 0
				vazz_nav_fallback_clear()
			vazz_task_clear()
		return

	// Exploration
	if(patrol_destination && get_dist(here, patrol_destination) <= VAZZ_PATROL_ARRIVE_DISTANCE)
		patrol_destination = null
		nav_path = null
		patrol_last_pos = null
		patrol_stuck = 0
		patrol_pause_until = world.time + rand(VAZZ_PATROL_PAUSE_MIN, VAZZ_PATROL_PAUSE_MAX)
		walk(src, 0)
		vazz_speak(10)
		return
	if(!patrol_destination)
		patrol_destination = vazz_next_patrol_destination(here)
		patrol_last_pos = null
		patrol_stuck = 0
		if(!patrol_destination)
			if(nav_plan_status == VAZZ_PLAN_DEFERRED || world.time < nav_isolated_until)
				return // the search is deferred to the next tick, or Vazz is waiting after confirmed isolation
			patrol_pause_until = world.time + VAZZ_PATROL_PAUSE_MAX
			explore_fails++
			if(explore_fails >= VAZZ_EXPLORE_FAIL_LIMIT)
				vazz_nav_reset_memory()
			return
		explore_fails = 0
	if(!vazz_nav_walk(here, patrol_destination, TRUE, VAZZ_NAV_MAX_DIGS_EXPLORE))
		nav_bad_goals[vazz_rock_key(patrol_destination)] = world.time + VAZZ_NAV_BAD_GOAL_TIME
		patrol_destination = null
		nav_path = null

// --------------------------------------------------------------------------
// Crusher. One ability for everyone: a destabilizer shot. The AI uses it against rock in the way; the player uses the "Crusher"
// action. It only shoots: no melee strike, no teleport and no replacement of the fan. Common cooldown
// VAZZ_CRUSHER_SHOT_COOLDOWN. Sounds are tied to events: crusher_shot is an actual shot, crusher_reload plays once
// when the next shot is ready.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_ready()
	return world.time >= crusher_shot_ready_at

/**
 * Fires a destabilizer shot toward the target.
 *
 * Returns the projectile, or null if the shot is impossible (reloading, no valid turf). The mob is not assigned to hammer_synced, and the crusher signal and trophies are not imitated: Vazz has no crusher item.
 *
 * Arguments:
 * * aim_target - The atom to shoot at.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_fire(atom/aim_target)
	if(!vazz_crusher_ready())
		return null
	var/turf/startloc = get_turf(src)
	var/turf/dest = get_turf(aim_target)
	if(!startloc || !dest || dest == startloc || dest.z != z)
		return null
	var/obj/projectile/destabilizer/vazz/shot = new(startloc)
	shot.firer = src
	shot.vazz_owner = src
	crusher_shot_id++
	shot.vazz_shot_id = crusher_shot_id
	crusher_shot_result = null
	shot.preparePixelProjectile(dest, src)
	shot.fire(get_angle(startloc, dest))
	playsound(src, 'sound/weapons/crusher_shot.ogg', 160, TRUE)
	crusher_shot_ready_at = world.time + VAZZ_CRUSHER_SHOT_COOLDOWN
	addtimer(CALLBACK(src, PROC_REF(vazz_crusher_reloaded), crusher_shot_id), VAZZ_CRUSHER_SHOT_COOLDOWN)
	return shot

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_reloaded(shot_id)
	if(QDELETED(src) || stat == DEAD || shot_id != crusher_shot_id)
		return
	playsound(src, 'sound/weapons/crusher_reload.ogg', 135)

/// A projectile reports its outcome: it hit or vanished. Foreign (stale) reports are ignored.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_shot_resolved(shot_id, hit)
	if(shot_id != crusher_shot_id || !isnull(crusher_shot_result))
		return
	crusher_shot_result = hit ? TRUE : FALSE

/// Manual mode: the "Crusher" action only shoots.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_attack(atom/aim_target)
	if(!vazz_crusher_ready())
		to_chat(src, span_warning("Крашер ещё перезаряжается."))
		return
	var/turf/aim_turf = get_turf(aim_target)
	if(!aim_turf || aim_turf == get_turf(src))
		return
	face_atom(aim_turf)
	vazz_pose(VAZZ_POSE_CRUSHER, 5)
	vazz_crusher_fire(aim_target)

/// If the crusher was interrupted (a target appeared, etc.): clear the busy state and the pose.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crusher_abort()
	task_busy_until = 0
	vazz_task_pose_clear()

// --------------------------------------------------------------------------
// Crusher: rock in the way
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_rock_key(turf/T)
	return "[T.x]:[T.y]:[T.z]"

/**
 * Checks whether a cell can be broken through.
 *
 * Only breakable rock (a mineral turf) qualifies, in an area where digging is allowed, without structures on the cell (spawners, buildings), without gibtonite (it explodes) and without rocks that already resisted. Walls, buildings, chasms and everything else do not qualify. The planner (vazz_nav_cost) uses the same check.
 *
 * Arguments:
 * * T - Cell to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_can_crush_rock(turf/T)
	if(!T || !ismineralturf(T) || istype(T, /turf/simulated/mineral/gibtonite))
		return FALSE
	if(!vazz_area_allowed(T) && vazz_area_allowed(get_turf(src)))
		return FALSE
	if(length(crusher_failed_rocks) && (vazz_rock_key(T) in crusher_failed_rocks))
		return FALSE
	for(var/obj/O in T)
		if(O.density || isstructure(O))
			return FALSE
	return TRUE

/**
 * A shot at rock.
 *
 * An attempt is counted by its outcome: Vazz waits until the projectile hits or vanishes and then checks the cell again by its coordinates (the old turf is replaced after destruction). After VAZZ_CRUSHER_ROCK_ATTEMPTS failures the rock is marked impassable and Vazz chooses another way. An unfired shot is cancelled if a target appears outside a fight, or if an attack starts during a fight.
 *
 * Arguments:
 * * rock - The rock turf to break.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_crush_rock(turf/rock)
	if(!vazz_can_crush_rock(rock))
		return
	var/rock_x = rock.x
	var/rock_y = rock.y
	var/rock_z = rock.z
	var/rock_key = vazz_rock_key(rock)
	var/in_combat = !!target
	var/turf/stand_turf = get_turf(src)
	// Outside a fight the same rock is shot again while it holds, at most VAZZ_CRUSHER_ROCK_ATTEMPTS times.
	while(TRUE)
		task_busy_until = world.time + VAZZ_CRUSHER_WINDUP + VAZZ_CRUSHER_SHOT_COOLDOWN + VAZZ_CRUSHER_RESULT_TIMEOUT + 10
		walk(src, 0)
		face_atom(rock)
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] замахивается крашером на каменную породу."))
		vazz_pose(VAZZ_POSE_CRUSHER, VAZZ_CRUSHER_WINDUP + 5)
		// The windup overlaps the reload, so repeated shots come at the crusher cooldown.
		SLEEP_CHECK_DEATH(src, max(VAZZ_CRUSHER_WINDUP, crusher_shot_ready_at - world.time))
		var/interrupted = in_combat ? (final_active || world.time < busy_until) : !!target
		rock = locate(rock_x, rock_y, rock_z)
		if(interrupted || client || !vazz_can_crush_rock(rock))
			vazz_crusher_abort() // combat comes first
			return
		var/obj/projectile/destabilizer/vazz/shot = vazz_crusher_fire(rock)
		if(!shot)
			vazz_crusher_abort()
			return
		var/waited = 0
		while(isnull(crusher_shot_result) && waited < VAZZ_CRUSHER_RESULT_TIMEOUT)
			SLEEP_CHECK_DEATH(src, 1)
			waited++
		SLEEP_CHECK_DEATH(src, 1)
		var/turf/after = locate(rock_x, rock_y, rock_z)
		if(!after || !ismineralturf(after))
			crusher_rock_attempts -= rock_key
			if(nav_escape_origin_area && nav_escape_dig_count < VAZZ_ESCAPE_MAX_DIGS)
				nav_escape_dig_count++
				nav_escape_no_route_count = 0
			break
		// The rock held (hit but not destroyed yet, or the projectile did not arrive): the attempt is counted.
		var/attempts = (crusher_rock_attempts[rock_key] || 0) + 1
		if(attempts >= VAZZ_CRUSHER_ROCK_ATTEMPTS)
			crusher_failed_rocks += rock_key
			crusher_rock_attempts -= rock_key
			if(length(crusher_failed_rocks) > 40)
				crusher_failed_rocks.Cut(1, 11)
			break
		crusher_rock_attempts[rock_key] = attempts
		if(length(crusher_rock_attempts) > 40)
			crusher_rock_attempts.Cut()
			crusher_rock_attempts[rock_key] = attempts
		// The route is still valid and is kept. In a fight, or if anything else needs him, he stops after this shot.
		patrol_last_pos = null
		patrol_stuck = 0
		if(in_combat || target || client || !patrol_enabled || world.time < busy_until || world.time < arena_shield_until || get_turf(src) != stand_turf)
			task_busy_until = 0
			vazz_task_pose_clear()
			return
	nav_path = null // turfs are replaced after destruction, a resisting rock is now impassable: replan
	nav_replan_at = 0
	patrol_last_pos = null
	patrol_stuck = 0
	task_busy_until = 0
	vazz_task_pose_clear()

// --------------------------------------------------------------------------
// Targets of patrol tasks: bodies of dead players (rescue) and corpses of ordinary fauna (feeding).
// There is no deliberate hunting of living fauna: Vazz does not look for it, mark it or kill it remotely.
// --------------------------------------------------------------------------

/**
 * Checks whether a mob is ordinary Lavaland fauna.
 *
 * Its faction is mining and nothing else: no boss, and any additional faction means allied, tamed or special.
 *
 * Arguments:
 * * L - Mob to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_plain_fauna(mob/living/L)
	if(!("mining" in L.faction) || ("boss" in L.faction))
		return FALSE
	for(var/faction_tag in L.faction)
		if(faction_tag != "mining")
			return FALSE
	return TRUE

/**
 * Checks whether a mob is living ordinary fauna that the player-controlled destabilizer may affect.
 *
 * Used by the destabilizer projectile only. AI combat targeting excludes ordinary living fauna. Players and anything with a mind, any megafauna, allied or tamed creatures and anything not standing on a floor are excluded.
 *
 * Arguments:
 * * L - Mob to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_valid_prey(mob/living/L)
	if(QDELETED(L) || L == src || L.stat == DEAD || L.client || L.mind)
		return FALSE
	if(ismegafauna(L) || ishuman(L))
		return FALSE
	if(!vazz_is_plain_fauna(L))
		return FALSE
	return isturf(L.loc)

/**
 * Checks whether a mob is a corpse suitable for feeding.
 *
 * A dead ordinary fauna creature in a place where Vazz has not healed recently and outside the exclusion radius of every active Lavaland tendril. Player bodies are deliberately excluded: they are needed for rescue and revival, and feeding on them would reward killing players.
 *
 * Arguments:
 * * L - Mob to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_valid_corpse(mob/living/L)
	if(QDELETED(L) || L == src || L.stat != DEAD || L.client || L.mind)
		return FALSE
	if(ismegafauna(L) || ishuman(L))
		return FALSE
	if(!vazz_is_plain_fauna(L))
		return FALSE
	var/turf/T = get_turf(L)
	if(!T || !isturf(L.loc))
		return FALSE
	for(var/obj/structure/spawner/lavaland/tendril in GLOB.tendrils)
		if(!QDELETED(tendril) && tendril.z == T.z && get_dist(T, tendril) <= VAZZ_FEED_TENDRIL_EXCLUSION_RADIUS)
			return FALSE // Do not turn a tendril's regular fauna spawns into a renewable healing source.
	var/expires = feed_sites[vazz_feed_site_key(T)]
	return !(expires > world.time)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_feed_site_key(turf/T)
	return "[T.z]:[round(T.x / VAZZ_FEED_SITE_GRID)]:[round(T.y / VAZZ_FEED_SITE_GRID)]"

/// Mob types that Vazz can track for evacuation.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_is_rescue_body_type(mob/living/L)
	if(ishuman(L))
		return !vazz_is_ashwalker(L)
	return isrobot(L)

/**
 * Checks whether a body can be rescued.
 *
 * It must be a dead human or cyborg on this level, inside the allowed territory. Ash Walkers of both types are not rescued: they remain Vazz's enemies, and this does not affect combat.
 *
 * Arguments:
 * * L - Body to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_valid_rescue_body(mob/living/L)
	if(QDELETED(L) || !vazz_is_rescue_body_type(L) || L.stat != DEAD)
		return FALSE
	if(ishuman(L) && vazz_is_ashwalker(L))
		return FALSE
	var/turf/T = get_turf(L)
	if(!T || T.z != z)
		return FALSE
	return vazz_area_allowed(T)

/**
 * Checks whether a human counts as crew.
 *
 * The human must carry an ID card or a PDA. Used for bodies that already exist (found through GLOB.dead_mob_list).
 *
 * Arguments:
 * * H - Human to check.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_has_crew_identification(mob/living/carbon/human/H)
	if(!H)
		return FALSE
	if(H.get_id_card())
		return TRUE
	if(is_pda(H.wear_id))
		return TRUE
	return FALSE

/// The nearest suitable body from the rescue queue.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_next_rescue_body()
	var/mob/living/best
	var/best_dist = INFINITY
	for(var/uid in rescue_queue.Copy())
		var/datum/weakref/body_ref = rescue_queue[uid]
		var/mob/living/L = body_ref ? body_ref.resolve() : null
		if(!L || !vazz_valid_rescue_body(L))
			rescue_queue -= uid
			handled_deaths -= uid
			continue
		var/turf/T = get_turf(L)
		if(nav_bad_goals[vazz_rock_key(T)] > world.time)
			continue
		var/dist = get_dist(src, T)
		if(dist < best_dist)
			best_dist = dist
			best = L
	return best

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_task_target_valid()
	var/mob/living/task_target = vazz_resolve_task_target()
	if(!task_target)
		return FALSE
	if(current_task == VAZZ_TASK_RESCUE)
		return !enraged && vazz_valid_rescue_body(task_target)
	return vazz_valid_corpse(task_target)

/// The nearest suitable fauna corpse nearby.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_find_corpse()
	var/mob/living/best
	var/best_dist = VAZZ_TASK_SCAN_RANGE + 1
	for(var/mob/living/L in range(VAZZ_TASK_SCAN_RANGE, src))
		if(!vazz_valid_corpse(L))
			continue
		var/dist = get_dist(src, L)
		if(dist < best_dist)
			best_dist = dist
			best = L
	return best

/// Task selection: rescuing a dead player first (normal mode only), then feeding if Vazz is wounded.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pick_task()
	if(!enraged)
		var/mob/living/body = vazz_next_rescue_body()
		if(body)
			current_task = VAZZ_TASK_RESCUE
			current_task_target = WEAKREF(body)
			current_task_until = world.time + VAZZ_RESCUE_TIMEOUT
			return
	if(health <= maxHealth * VAZZ_FEED_HEALTH_THRESHOLD && world.time >= feed_ready_at && feed_total < maxHealth * VAZZ_FEED_TOTAL_CAP_FRACTION)
		var/mob/living/corpse = vazz_find_corpse()
		if(corpse)
			current_task = VAZZ_TASK_FEED
			current_task_target = WEAKREF(corpse)
			current_task_until = world.time + VAZZ_TASK_TIMEOUT

// --------------------------------------------------------------------------
// Feeding on corpses. The only regular source of self-healing (see also vazz_arena_escape_enrage).
// Protection against endless healing: a corpse is eaten whole (it cannot be used again), there is a cooldown between
// feedings, healing in one place (a VAZZ_FEED_SITE_GRID cell) is not allowed more often than VAZZ_FEED_SITE_COOLDOWN,
// and there is a ceiling on the total healing per lifetime. Damage can interrupt feeding: it is reset and the corpse is not spent.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_feed(datum/weakref/corpse_ref)
	var/mob/living/corpse = corpse_ref ? corpse_ref.resolve() : null
	if(!corpse || !vazz_valid_corpse(corpse) || get_dist(src, corpse) > 1)
		return
	task_busy_until = world.time + VAZZ_FEED_TIME + 10
	walk(src, 0)
	face_atom(corpse)
	var/start_health = health
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] склоняется над [corpse]."))
	vazz_pose("vazz_feed", VAZZ_FEED_TIME)
	playsound(src, 'sound/misc/demon_consume.ogg', 40, TRUE, -1) // TODO(sound): eating
	// Do not keep a strong reference to the corpse across the sleep.
	corpse = null
	SLEEP_CHECK_DEATH(src, VAZZ_FEED_TIME)
	corpse = corpse_ref ? corpse_ref.resolve() : null
	if(target || client || health < start_health || !corpse || !vazz_valid_corpse(corpse) || get_dist(src, corpse) > 1)
		vazz_crusher_abort()
		return
	var/heal = min(round(maxHealth * VAZZ_FEED_HEAL_FRACTION), round(maxHealth * VAZZ_FEED_TOTAL_CAP_FRACTION) - feed_total, maxHealth - health)
	if(heal <= 0)
		vazz_crusher_abort()
		return
	var/turf/corpse_turf = get_turf(corpse)
	feed_sites[vazz_feed_site_key(corpse_turf)] = world.time + VAZZ_FEED_SITE_COOLDOWN
	adjustHealth(-heal)
	feed_total += heal
	feed_ready_at = world.time + VAZZ_FEED_COOLDOWN
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] поглощает останки [corpse]."))
	qdel(corpse)
	task_busy_until = 0
	vazz_task_pose_clear()

// --------------------------------------------------------------------------
// Building figures. All cells and points are computed ONCE at the start of the telegraph.
// figures is an associative list: anchor -> list of beam end cells.
// danger is the list of cells that will take damage.
// --------------------------------------------------------------------------

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_new_anchor(turf/where, lifetime = VAZZ_ANCHOR_LIFETIME, anchor_type = /obj/effect/vazz_beam_anchor)
	var/obj/effect/vazz_beam_anchor/anchor = new anchor_type(where)
	QDEL_IN(anchor, lifetime)
	if(final_active)
		final_effects += WEAKREF(anchor)
	return anchor

/**
 * Adds a cross of four beams from the center.
 *
 * A beam stops at a wall (a dense turf) and at the map edge (get_step returns null). With diagonal = TRUE the cross is an "X" instead of a "+".
 *
 * Arguments:
 * * figures - Associative list anchor -> beam end cells; updated.
 * * danger - List of cells that will take damage; updated.
 * * center - Turf the beams start from.
 * * arm_length - Length of every beam in cells.
 * * diagonal - TRUE for an "X", FALSE for a "+".
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_add_cross(list/figures, list/danger, turf/center, arm_length, diagonal)
	if(!center)
		return
	var/list/arm_dirs
	if(diagonal)
		arm_dirs = list(NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)
	else
		arm_dirs = list(NORTH, SOUTH, EAST, WEST)
	var/list/ends = list()
	danger |= center
	for(var/arm_dir in arm_dirs)
		var/turf/arm_end
		var/turf/step_turf = center
		for(var/i in 1 to arm_length)
			step_turf = get_step(step_turf, arm_dir)
			if(!step_turf || step_turf.density)
				break
			danger |= step_turf
			arm_end = step_turf
		if(arm_end)
			ends += arm_end
	figures[vazz_new_anchor(center)] = ends

/**
 * Returns the turf at the given distance from start along the given angle.
 *
 * The angle is measured like Legion's: 0 is north, clockwise. The offset is normalised so that the length along the major axis is exactly range cells, and clamp keeps the point on the map.
 *
 * Arguments:
 * * start - Turf the line starts from.
 * * beam_angle - Angle of the line in degrees.
 * * range - Length along the major axis, in cells.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_turf_at_angle(turf/start, beam_angle, range)
	var/dir_x = sin(beam_angle)
	var/dir_y = cos(beam_angle)
	// Normalise so that the length along the major axis is exactly range cells.
	var/major = max(abs(dir_x), abs(dir_y))
	return locate(clamp(round(start.x + dir_x / major * range), 1, world.maxx), clamp(round(start.y + dir_y / major * range), 1, world.maxy), start.z)

/// The far end of a beam from start toward aim. The angle is taken with the same get_angle() that Legion uses.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_far_turf(turf/start, turf/aim, range)
	return vazz_turf_at_angle(start, get_angle(start, aim), range)

/**
 * Adds a beam from start toward aim, up to range cells long.
 *
 * The beam stops at a wall. Returns the anchor of the beam, or null if the beam would be empty.
 *
 * Arguments:
 * * figures - Associative list anchor -> beam end cells; updated.
 * * danger - List of cells that will take damage; updated.
 * * start - Turf the beam starts from.
 * * aim - Turf the beam points at.
 * * range - Maximum length of the beam in cells.
 * * anchor_type - Type of the beam anchor to create.
 * * anchor_lifetime - How long the anchor lives.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_add_lance(list/figures, list/danger, turf/start, turf/aim, range, anchor_type = /obj/effect/vazz_beam_anchor, anchor_lifetime = VAZZ_ANCHOR_LIFETIME)
	if(!start || !aim)
		return
	var/turf/far_turf = vazz_far_turf(start, aim, range)
	if(!far_turf)
		return
	var/turf/lance_end
	for(var/turf/lance_turf as anything in get_line(start, far_turf))
		if(lance_turf == start)
			continue
		if(lance_turf.density)
			break
		danger |= lance_turf
		lance_end = lance_turf
	if(!lance_end)
		return
	var/obj/effect/vazz_beam_anchor/anchor = vazz_new_anchor(start, anchor_lifetime, anchor_type)
	figures[anchor] = list(lance_end)
	return anchor

/**
 * Picks a turf around aim_turf at a distance between min_dist and max_dist.
 *
 * The way to the target must not run into a wall. With solid_ground = TRUE the cell must also be free of lava, chasms and obstacles.
 *
 * Arguments:
 * * aim_turf - Turf to pick a cell around.
 * * min_dist - Minimum distance from aim_turf.
 * * max_dist - Maximum distance from aim_turf.
 * * solid_ground - If TRUE, only solid ground is acceptable.
 * * base_angle - If set, the cell is picked to the side (50-110 degrees either way) of this direction.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pick_turf_around(turf/aim_turf, min_dist, max_dist, solid_ground = FALSE)
	for(var/attempt in 1 to 6)
		var/pick_angle = rand(0, 359)
		var/pick_dist = rand(min_dist, max_dist)
		var/turf/candidate = locate(round(aim_turf.x + sin(pick_angle) * pick_dist), round(aim_turf.y + cos(pick_angle) * pick_dist), aim_turf.z)
		if(!candidate || candidate.density)
			continue
		if(solid_ground && (islava(candidate) || ischasm(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE)))
			continue
		var/blocked = FALSE
		for(var/turf/line_turf as anything in get_line(candidate, aim_turf))
			if(line_turf.density)
				blocked = TRUE
				break
		if(!blocked)
			return candidate
	return null

// --------------------------------------------------------------------------
// Drawing, damage, projectiles
// --------------------------------------------------------------------------

/// Draws beams for all figures. The telegraph and the real discharge use different beam types.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_draw(list/figures, beam_time, beam_type)
	for(var/obj/effect/vazz_beam_anchor/anchor in figures)
		for(var/turf/end_turf in figures[anchor])
			anchor.Beam(end_turf, icon_state = "death_laser", time = beam_time, maxdistance = INFINITY, beam_type = beam_type, layer = ON_EDGED_TURF_LAYER)

/**
 * How far a vazz_bolt fired from start at fire_angle can fly before it hits an obstacle.
 *
 * Walks the straight line the projectile follows (it starts in the middle of start and flies at fire_angle) tile by tile and stops at the first tile that would stop it: dense turfs and dense objects that are not mobs, which includes the arena barrier. Mobs are not obstacles: a projectile that reaches a player is meant to hit them. The projectile itself moves in small pixel steps; walking the tile edges visits the same tiles in far fewer steps.
 *
 * Returns the distance in cells from the middle of start to the edge of the obstacle, or range if nothing is in the way.
 *
 * Arguments:
 * * start - Turf the projectile is fired from.
 * * fire_angle - Angle the projectile is fired at (0 is north, clockwise).
 * * range - Distance after which the search stops.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_bolt_flight(turf/start, fire_angle, range)
	var/dir_x = sin(fire_angle)
	var/dir_y = cos(fire_angle)
	// A component that is practically zero never crosses an edge: it must not turn into a division by zero.
	var/delta_x = abs(dir_x) > 0.0001 ? 1 / abs(dir_x) : INFINITY
	var/delta_y = abs(dir_y) > 0.0001 ? 1 / abs(dir_y) : INFINITY
	// Distance along the line to the first vertical and horizontal tile edge: half a tile from the middle of the start.
	var/edge_x = delta_x / 2
	var/edge_y = delta_y / 2
	var/step_x = dir_x > 0 ? 1 : -1
	var/step_y = dir_y > 0 ? 1 : -1
	var/cell_x = start.x
	var/cell_y = start.y
	while(TRUE)
		var/entered_at
		if(abs(edge_x - edge_y) < 0.0001)
			// Exactly through a corner.
			entered_at = edge_x
			cell_x += step_x
			cell_y += step_y
			edge_x += delta_x
			edge_y += delta_y
		else if(edge_x < edge_y)
			entered_at = edge_x
			cell_x += step_x
			edge_x += delta_x
		else
			entered_at = edge_y
			cell_y += step_y
			edge_y += delta_y
		if(entered_at >= range)
			return range
		var/turf/entered = locate(cell_x, cell_y, start.z)
		if(!entered || entered.is_blocked_turf(exclude_mobs = TRUE))
			return entered_at

/**
 * Plans the projectiles of one volley: which of them can actually fly, and how far.
 *
 * The result is used both for the warning lines and for the projectiles, so the two always agree. A projectile that could fly fewer than min_flight cells is left out.
 *
 * Returns a list of list(fire_angle, free_cells), possibly empty.
 *
 * Arguments:
 * * start - Turf the projectiles are fired from.
 * * base_angle - Angle of the central projectile, as given to get_angle().
 * * angles - Angle offsets of the projectiles.
 * * range - Longest flight that matters (the length of the warning line), in cells.
 * * min_flight - Shortest flight that is worth a projectile.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_trace_volley(turf/start, base_angle, list/angles, range, min_flight = VAZZ_BOLT_MIN_FLIGHT)
	var/list/flights = list()
	if(!start || start.is_blocked_turf(exclude_mobs = TRUE))
		return flights
	for(var/angle_offset in angles)
		var/fire_angle = base_angle + angle_offset
		var/free_cells = vazz_bolt_flight(start, fire_angle, range)
		if(free_cells >= min_flight)
			flights += list(list(fire_angle, free_cells))
	return flights

/**
 * Plans a projectile fan: compares a few skull positions and returns the one from which most of the fan can actually fly.
 *
 * Returns list(skull_turf, flights) (see vazz_trace_volley), or null if no position gives a useful fan.
 *
 * Arguments:
 * * aim_turf - Turf the fan is aimed at.
 * * angles - Angle offsets of the projectiles.
 * * range - Length of the warning lines in cells.
 * * spots - Fixed skull positions to choose from. If there are none, positions are picked around aim_turf.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_plan_fan(turf/aim_turf, list/angles, range, list/spots)
	var/turf/best_spot
	var/list/best_flights
	for(var/attempt in 1 to VAZZ_BOLT_SPOT_CANDIDATES)
		var/turf/spot = length(spots) ? pick(spots) : vazz_pick_turf_around(aim_turf, VAZZ_BLASTER_MIN_DISTANCE, VAZZ_BLASTER_MAX_DISTANCE)
		if(!spot || spot == aim_turf)
			continue
		var/list/flights = vazz_trace_volley(spot, get_angle(spot, aim_turf), angles, range, clamp(get_dist(spot, aim_turf), 1, VAZZ_BOLT_MIN_FLIGHT))
		if(length(flights) > length(best_flights))
			best_spot = spot
			best_flights = flights
			if(length(flights) == length(angles))
				break
	if(!best_spot)
		return null
	return list(best_spot, best_flights)

/**
 * Draws the warning of a projectile attack: one thin continuous line per planned projectile, instead of a wide laser beam.
 *
 * The lines come from the same plan as the projectiles (vazz_trace_volley), so every line lies on the path a projectile will fly and ends where it would be stopped. Lasers do not use this: they keep vazz_draw().
 *
 * Arguments:
 * * start - Turf the projectiles are fired from.
 * * flights - The plan: list of list(fire_angle, free_cells).
 * * duration - How long the warning stays (the windup).
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_draw_bolt_paths(turf/start, list/flights, duration)
	if(!start)
		return
	for(var/list/flight as anything in flights)
		new /obj/effect/temp_visual/vazz_bolt_path(start, duration, flight[1], flight[2])

/**
 * Damages a single target.
 *
 * Does not hit himself, the dead, targets already in already_hit, or anything vazz_can_harm() rejects (allies, neutral Kidans, other bosses). Returns TRUE if damage was dealt.
 *
 * Arguments:
 * * victim - The mob to damage.
 * * damage - Amount of damage.
 * * damage_type - Type of damage.
 * * already_hit - List of mobs already hit by this discharge; the victim is added to it.
 * * hit_message - Message shown to the victim.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_hit(mob/living/victim, damage, damage_type, list/already_hit, hit_message)
	if(victim == src || victim.stat == DEAD || (victim in already_hit) || !vazz_can_harm(victim))
		return FALSE
	already_hit += victim
	victim.apply_damage(damage, damage_type)
	to_chat(victim, span_userdanger(hit_message))
	return TRUE

/// Damage to the danger cells. Every target takes damage once per discharge.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_discharge(list/figures, list/danger, damage, atom/sound_source = src)
	playsound(get_turf(sound_source), 'sound/effects/basscannon.ogg', 200, TRUE)
	vazz_draw(figures, VAZZ_FIRE_TIME, /obj/effect/ebeam)
	var/list/already_hit = list()
	for(var/turf/danger_turf in danger)
		for(var/mob/living/victim in danger_turf)
			vazz_hit(victim, damage, BURN, already_hit, "Луч обжигает вас.")

/**
 * Telegraph, wait, then discharge.
 *
 * Returns TRUE if Vazz survived the preparation. SLEEP_CHECK_DEATH returns early on death, so the discharge does not happen then.
 *
 * Arguments:
 * * figures - Associative list anchor -> beam end cells.
 * * danger - List of cells that take damage.
 * * windup - Time between the telegraph and the discharge.
 * * damage - Damage dealt by the discharge.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_telegraph_and_fire(list/figures, list/danger, windup, damage)
	vazz_draw(figures, windup, /obj/effect/ebeam/disintegration_telegraph)
	playsound(loc, 'sound/effects/basscannon.ogg', 200, TRUE)
	var/serial = final_serial
	SLEEP_CHECK_DEATH(src, windup)
	if(serial != final_serial)
		return FALSE // The final phase started or ended meanwhile.
	vazz_discharge(figures, danger, damage)
	return TRUE

/// A single projectile. Where it can fly has already been planned (vazz_trace_volley), so there is no separate obstacle check here.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shoot_projectile(atom/source, turf/aim_turf, angle, damage = VAZZ_BOLT_DAMAGE)
	var/turf/startloc = get_turf(source)
	if(!startloc || !aim_turf || startloc == aim_turf)
		return
	var/obj/projectile/vazz_bolt/bolt = new(startloc)
	bolt.preparePixelProjectile(aim_turf, source)
	bolt.firer = src
	bolt.damage = vazz_damage(damage)
	bolt.fire(angle)
	if(final_active)
		final_effects += WEAKREF(bolt)

// --------------------------------------------------------------------------
// Charge (inspired by the Legionnaire's charge)
// --------------------------------------------------------------------------

/**
 * One charge: a telegraph of VAZZ_CHARGE_LENGTH cells, a wait, then fast movement along the fixed direction.
 *
 * Knocks down, throws back and slows everyone in the way (each once). Returns TRUE if Vazz is still alive.
 *
 * Arguments:
 * * aim_turf - Turf that fixes the direction of the charge.
 * * windup - Time between the telegraph and the start of the charge.
 * * damage - Damage dealt to each victim.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_charge_once(turf/aim_turf, windup, damage)
	var/turf/origin = get_turf(src)
	var/move_dir = get_dir(origin, aim_turf)
	if(!move_dir)
		move_dir = dir
	var/turf/telegraph_turf = origin
	for(var/i in 1 to VAZZ_CHARGE_LENGTH)
		telegraph_turf = get_step(telegraph_turf, move_dir)
		if(!telegraph_turf)
			break
		new /obj/effect/temp_visual/dragon_swoop/legionnaire/vazz(telegraph_turf)
	setDir(move_dir)
	playsound(src, 'sound/misc/demon_attack1.ogg', 200, TRUE)
	visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] подаётся вперёд, готовясь к рывку!"))
	vazz_pose("vazz_charge_windup", windup)
	var/serial = final_serial
	SLEEP_CHECK_DEATH(src, windup)
	if(serial != final_serial)
		return
	vazz_pose("vazz_charge", VAZZ_CHARGE_LENGTH * (VAZZ_CHARGE_STEP_TIME + 1))

	var/list/hit_targets = list()
	for(var/i in 1 to VAZZ_CHARGE_LENGTH)
		var/turf/step_turf = get_step(get_turf(src), move_dir)
		if(ismineralturf(step_turf))
			var/turf/simulated/mineral/mineral = step_turf
			mineral.attempt_drill()
			// The cell may have changed after drilling.
			step_turf = get_step(get_turf(src), move_dir)
		if(!step_turf || step_turf.density || islava(step_turf) || ischasm(step_turf) || step_turf.is_blocked_turf(exclude_mobs = TRUE))
			break
		// Do not go beyond the map edge.
		if(step_turf.x > world.maxx - 2 || step_turf.x < 2 || step_turf.y > world.maxy - 2 || step_turf.y < 2)
			break
		forceMove(step_turf)
		playsound(src, 'sound/effects/bang.ogg', 100, TRUE)
		for(var/mob/living/victim in step_turf)
			if(!vazz_hit(victim, damage, BRUTE, hit_targets, "[DECLENT_RU_CAP(src, NOMINATIVE)] сбивает вас с ног!"))
				continue
			victim.throw_at(get_edge_target_turf(src, move_dir), VAZZ_CHARGE_THROW_RANGE, 1.3, src)
			victim.Slowed(3 SECONDS)
			victim.Weaken(0.1 SECONDS)
		SLEEP_CHECK_DEATH(src, VAZZ_CHARGE_STEP_TIME)
		if(serial != final_serial)
			return
	vazz_pose_clear()
	return TRUE

/**
 * Returns how many separate charges the series contains.
 *
 * Normal mode: 3 (4 strictly below 50% health). Hard mode: 4 (5 at 50% health and below). The normal-mode boundary is strict ("<"), the hard-mode boundary is vazz_is_wounded() ("<="): at exactly 50% a normal-mode series is still 3 and a hard-mode series is already 5.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_charge_series_length()
	if(enraged)
		return vazz_is_wounded() ? VAZZ_CHARGE_SERIES_ENRAGED_WOUNDED : VAZZ_CHARGE_SERIES_ENRAGED
	return (health < maxHealth * 0.5) ? VAZZ_CHARGE_SERIES_WOUNDED : VAZZ_CHARGE_SERIES

/// A new target for the next charge of the series. Chosen before its telegraph (the direction does not change after the telegraph).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_pick_charge_target(atom/current)
	var/list/candidates = vazz_combat_candidates()
	if(length(candidates) >= 2)
		var/atom/picked = vazz_select_attack_target(current)
		vazz_announce_target(picked)
		return picked
	if(vazz_target_ok(current))
		return current
	if(length(candidates))
		return candidates[1]
	return null

/**
 * A series of charges.
 *
 * The length of the series is fixed at the start, and the busy time is counted for all charges (each has its own telegraph). If the series is interrupted (the target is lost), the unplayed part does not keep Vazz busy.
 * After the FINAL charge of a complete series (and only then) Vazz stands still for VAZZ_CHARGE_PUNISH_WINDOW (see vazz_charge_punish_window).
 *
 * Arguments:
 * * aim_target - Target of the first charge; the later charges may choose a new target.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_charge_attack(atom/aim_target)
	var/charge_count = vazz_charge_series_length()
	var/windup = vazz_time(VAZZ_CHARGE_WINDUP)
	var/followup_windup = vazz_time(VAZZ_CHARGE_FOLLOWUP_WINDUP)
	var/recovery = vazz_time(VAZZ_CHARGE_RECOVERY)
	var/move_time = VAZZ_CHARGE_LENGTH * VAZZ_CHARGE_STEP_TIME
	var/total_time = recovery + windup + move_time + (charge_count - 1) * (followup_windup + move_time)
	vazz_lock_state(total_time, recovery)
	charge_ready_at = world.time + (phase_two ? VAZZ_PHASE2_CHARGE_COOLDOWN : VAZZ_CHARGE_COOLDOWN)
	for(var/i in 1 to charge_count)
		if(i > 1 || !vazz_target_ok(aim_target))
			// The target can change between charges: before the next one's telegraph. A charge that was already shown is not re-aimed.
			aim_target = vazz_pick_charge_target(aim_target)
		if(!aim_target)
			vazz_cancel_attack(recovery)
			return
		var/turf/aim_turf = get_turf(aim_target)
		if(!aim_turf || aim_turf.z != z)
			vazz_cancel_attack(recovery)
			return
		if(!vazz_charge_once(aim_turf, (i == 1) ? windup : followup_windup, vazz_damage(VAZZ_CHARGE_DAMAGE)))
			return
	// The whole series has been played: a single punish window, not one per charge.
	vazz_charge_punish_window()

/**
 * The ending of a complete charge series: Vazz stops, a ring of blood spikes erupts around him, and for
 * VAZZ_CHARGE_PUNISH_WINDOW he can be hit safely.
 *
 * The attack lock is extended with vazz_lock_state() (no new attacks, no melee, no walking: see also Move()), and swat
 * is suppressed through swat_suppressed_until, so VAZZ_SWAT_DURING_RECOVERY keeps working for every other attack.
 * Vazz is NOT shielded and stays vulnerable. The spikes are only a visual: they deal no damage and do not stun.
 * Everything here expires by itself through world.time comparisons, so nothing can stay stuck.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_charge_punish_window()
	var/window = VAZZ_CHARGE_PUNISH_WINDOW
	vazz_lock_state(window, window)
	charge_punish_until = busy_until
	swat_suppressed_until = busy_until
	vazz_pose_clear()
	visible_message(span_warning("Земля вокруг [declent_ru(GENITIVE)] вспухает кровавыми шипами. [DECLENT_RU_CAP(src, NOMINATIVE)] замирает, переводя дух."))
	var/window_end = busy_until
	while(world.time < window_end)
		vazz_blood_spike_ring()
		SLEEP_CHECK_DEATH(src, min(VAZZ_SPIKE_RING_PULSE, window_end - world.time))

/// One eruption of the spike ring around center (Vazz himself by default). The spikes rise one after another around the circle.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blood_spike_ring(turf/center)
	if(!center)
		center = get_turf(src)
	if(!center)
		return
	playsound(center, 'sound/misc/demon_attack1.ogg', 60, TRUE)
	var/list/used = list()
	for(var/i in 0 to VAZZ_SPIKE_RING_COUNT - 1)
		var/spike_angle = i * 360 / VAZZ_SPIKE_RING_COUNT
		var/turf/spike_turf = locate(round(center.x + sin(spike_angle) * VAZZ_SPIKE_RING_RADIUS), round(center.y + cos(spike_angle) * VAZZ_SPIKE_RING_RADIUS), center.z)
		if(!spike_turf || (spike_turf in used))
			continue
		used += spike_turf
		addtimer(CALLBACK(src, PROC_REF(vazz_blood_spike), spike_turf), round(i * VAZZ_SPIKE_RING_STEP))

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blood_spike(turf/spike_turf)
	if(QDELETED(src) || stat == DEAD || !spike_turf)
		return
	new /obj/effect/temp_visual/blood_spike/vazz(spike_turf)

// --------------------------------------------------------------------------
// Cross discharge "+"
// --------------------------------------------------------------------------

/// Below 50% health or in enraged mode it is immediately followed by an "X" at the target's new position.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_cross_attack(atom/aim_target)
	var/windup = vazz_time(VAZZ_CROSS_WINDUP)
	var/follow_up = enraged || vazz_is_wounded()
	var/followup_windup = vazz_time(VAZZ_FOLLOWUP_WINDUP)
	var/recovery = vazz_time(VAZZ_CROSS_RECOVERY)
	vazz_lock_state(windup + (follow_up ? followup_windup : 0) + recovery, recovery)
	vazz_pose("vazz_cross", windup + (follow_up ? followup_windup : 0))

	var/list/figures = list()
	var/list/danger = list()
	// The center is taken from the target's current position and never changes: the beams do not chase the player.
	vazz_add_cross(figures, danger, get_turf(aim_target), VAZZ_CROSS_ARM_LENGTH, FALSE)
	if(!length(figures))
		return
	visible_message(span_warning("Пластины H.E.C.K. Mk II на [declent_ru(PREPOSITIONAL)] тускло светятся. На земле проступают линии."))
	vazz_speak(35)
	if(!vazz_telegraph_and_fire(figures, danger, windup, vazz_damage(VAZZ_CROSS_DAMAGE)))
		return
	if(!follow_up)
		return

	// The second figure: a diagonal "X" at the target's new position, with its own telegraph.
	if(!vazz_target_ok(aim_target))
		vazz_cancel_attack(recovery)
		return
	var/turf/second_center = get_turf(aim_target)
	if(!second_center || second_center.z != z)
		vazz_cancel_attack(recovery)
		return
	var/list/second_figures = list()
	var/list/second_danger = list()
	vazz_add_cross(second_figures, second_danger, second_center, VAZZ_CROSS_ARM_LENGTH, TRUE)
	if(!length(second_figures))
		return
	visible_message(span_warning("Свет в пластинах H.E.C.K. Mk II смещается. Проступает вторая фигура."))
	vazz_telegraph_and_fire(second_figures, second_danger, followup_windup, vazz_damage(VAZZ_CROSS_DAMAGE))

// --------------------------------------------------------------------------
// Teleport shot (inspired by the Colossus shot)
// --------------------------------------------------------------------------

/**
 * One shot: shows the trajectory of each of the 6 projectiles, waits, then fires them in a fan toward the target.
 *
 * The direction is fixed at the start of the preparation. Returns TRUE if Vazz is still alive.
 *
 * Arguments:
 * * aim_turf - Turf the fan is aimed at.
 * * windup - Time between showing the cone and firing.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shot_fire(turf/aim_turf, windup)
	var/turf/origin = get_turf(src)
	var/base_angle = get_angle(origin, aim_turf)
	var/static/list/shot_angles = list(12.5, 7.5, 2.5, -2.5, -7.5, -12.5)
	// One plan for the warning and for the projectiles below.
	var/list/flights = vazz_trace_volley(origin, base_angle, shot_angles, VAZZ_SHOT_RANGE, clamp(get_dist(origin, aim_turf), 1, VAZZ_BOLT_MIN_FLIGHT))
	face_atom(aim_turf)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] достает дробовик. Перед ним расходится конус света."))
	vazz_pose("vazz_shot_fire_bloody", windup)
	vazz_draw_bolt_paths(origin, flights, windup)
	playsound(src, 'sound/magic/clockwork/invoke_general.ogg', 200, TRUE, 2)
	var/serial = final_serial
	SLEEP_CHECK_DEATH(src, windup)
	if(serial != final_serial)
		return
	playsound(src, 'sound/magic/clockwork/invoke_general.ogg', 200, TRUE, 2)
	vazz_pose("vazz_shot_fire_bloody", VAZZ_POSE_SHOT_FIRE)
	for(var/list/flight as anything in flights)
		vazz_shoot_projectile(src, aim_turf, flight[1])
	return TRUE

/**
 * Teleports to a distance of 5-7 cells from the target (2-3 in the second phase) and shoots.
 *
 * Below 50% health or in enraged mode there are two shots in a row. Also serves as the answer to a player who stands point-blank.
 *
 * Arguments:
 * * aim_target - The target to shoot at.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_shot_attack(atom/aim_target)
	var/shot_count = (enraged || vazz_is_wounded()) ? 2 : 1
	var/windup = vazz_time(VAZZ_SHOT_WINDUP)
	var/recovery = vazz_time(VAZZ_SHOT_RECOVERY)
	var/min_blink = phase_two ? VAZZ_PHASE2_SHOT_BLINK_MIN_DISTANCE : VAZZ_SHOT_BLINK_MIN_DISTANCE
	var/max_blink = phase_two ? VAZZ_PHASE2_SHOT_BLINK_MAX_DISTANCE : VAZZ_SHOT_BLINK_MAX_DISTANCE
	vazz_lock_state(shot_count * windup + recovery, recovery)
	for(var/i in 1 to shot_count)
		var/turf/aim_turf = get_turf(aim_target)
		if(!vazz_target_ok(aim_target) || !aim_turf || aim_turf.z != z)
			vazz_cancel_attack(recovery)
			return
		var/turf/blink_turf = vazz_pick_turf_around(aim_turf, min_blink, max_blink, TRUE)
		if(blink_turf)
			vazz_pose("vazz_shot_fire_bloody", VAZZ_POSE_SHOT_HOP)
			vazz_blink(blink_turf)
		if(!vazz_shot_fire(aim_turf, windup))
			return
	vazz_pose("vazz_shot_reload", recovery)

// --------------------------------------------------------------------------
// Skull blasters (in the spirit of the Gaster Blaster)
// --------------------------------------------------------------------------

/**
 * A skull appears, aims at a turf, shows a telegraph and fires a beam.
 *
 * Arguments:
 * * skull_turf - Turf where the skull appears.
 * * aim_turf - Turf the skull aims at.
 * * windup - Time between the telegraph and the beam.
 * * damage - Damage dealt by the beam.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_skull_blast(turf/skull_turf, turf/aim_turf, windup, damage)
	var/list/figures = list()
	var/list/danger = list()
	var/obj/effect/vazz_beam_anchor/skull/skull = vazz_add_lance(figures, danger, skull_turf, aim_turf, VAZZ_BLASTER_RANGE, /obj/effect/vazz_beam_anchor/skull, windup + VAZZ_FIRE_TIME + VAZZ_SKULL_LEAVE_TIME + 1 SECONDS)
	if(!skull)
		return
	skull.appear(get_angle(skull_turf, aim_turf))
	vazz_draw(figures, windup, /obj/effect/ebeam/disintegration_telegraph)
	addtimer(CALLBACK(src, PROC_REF(vazz_skull_discharge), skull, figures, danger, damage), windup)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_skull_discharge(obj/effect/vazz_beam_anchor/skull/skull, list/figures, list/danger, damage)
	if(QDELETED(src) || stat == DEAD || QDELETED(skull))
		return
	vazz_discharge(figures, danger, damage, skull)
	skull.leave()

/**
 * Builds the formation of the blasters attack: parallel skull lanes.
 *
 * The skulls stand in a row behind the target, VAZZ_BLASTER_LANE_SPACING cells apart, and every skull fires straight ahead along the same axis, so the beams never cross. One lane passes through the target's cell (the target has to move), and the two cells between neighbouring lanes are always safe. The row is perpendicular to the firing direction; the direction with the most usable lanes is chosen (random on a tie), and the sweep runs from one end of the row to the other (which end is random).
 *
 * Returns a list of (skull turf, aim turf) pairs in firing order. Lanes whose skull would stand in rock or whose first cell is blocked are left out; the list is empty if no lane is usable.
 *
 * Arguments:
 * * center - Turf the formation is built around (the target's position when the attack starts).
 * * lane_count - Number of lanes.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blaster_lanes(turf/center, lane_count)
	var/static/list/fire_dirs = list(NORTH, SOUTH, EAST, WEST)
	var/depth = rand(VAZZ_BLASTER_MIN_DISTANCE, VAZZ_BLASTER_MAX_DISTANCE)
	var/mirror = prob(50) ? -1 : 1
	// Lanes are numbered so that lane 0 passes through the target.
	var/first_lane = -round((lane_count - 1) / 2)
	var/start_index = rand(1, length(fire_dirs))
	var/list/best_lanes = list()
	for(var/dir_step in 0 to length(fire_dirs) - 1)
		var/fire_dir = fire_dirs[((start_index + dir_step - 1) % length(fire_dirs)) + 1]
		var/fire_dx = (fire_dir & EAST) ? 1 : ((fire_dir & WEST) ? -1 : 0)
		var/fire_dy = (fire_dir & NORTH) ? 1 : ((fire_dir & SOUTH) ? -1 : 0)
		var/row_dx = -fire_dy * mirror
		var/row_dy = fire_dx * mirror
		var/list/lanes = list()
		for(var/lane_index in 0 to lane_count - 1)
			var/lane_offset = (first_lane + lane_index) * VAZZ_BLASTER_LANE_SPACING
			var/turf/skull_turf = locate(center.x - fire_dx * depth + row_dx * lane_offset, center.y - fire_dy * depth + row_dy * lane_offset, center.z)
			if(!skull_turf || skull_turf.density)
				continue
			var/turf/aim_turf = locate(skull_turf.x + fire_dx * VAZZ_BLASTER_LANE_AIM, skull_turf.y + fire_dy * VAZZ_BLASTER_LANE_AIM, center.z)
			var/turf/first_step = get_step(skull_turf, fire_dir)
			if(!aim_turf || !first_step || first_step.density)
				continue
			lanes += list(list(skull_turf, aim_turf))
		if(length(lanes) > length(best_lanes))
			best_lanes = lanes
	return best_lanes

/**
 * The blasters attack: a row of skulls appears behind the target and fires parallel beams one after another (a sweep).
 *
 * The formation is fixed once, from the target's position when the attack starts (see vazz_blaster_lanes), and every telegraph is shown for the full windup, so nothing homes in on the player: the player has to step into a gap between the lanes. If the target is lost, the skulls that have already appeared still fire, and the rest of the attack is cancelled.
 *
 * Arguments:
 * * aim_target - The target the formation is built around.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blasters_attack(atom/aim_target)
	var/serial = final_serial
	var/windup = vazz_time(VAZZ_BLASTER_WINDUP)
	var/stagger = vazz_time(VAZZ_BLASTER_STAGGER)
	var/skull_count = VAZZ_BLASTER_COUNT
	if(vazz_is_wounded())
		skull_count++
	if(enraged)
		skull_count++
	var/recovery = vazz_time(VAZZ_BLASTER_RECOVERY)
	vazz_lock_state(windup + stagger * skull_count + recovery, recovery)
	vazz_pose("vazz_blasters", windup + stagger * skull_count)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] сжимает кулак. Из пустоты проступают черепа."))
	var/turf/center = get_turf(aim_target)
	if(!vazz_target_ok(aim_target) || !center || center.z != z)
		vazz_cancel_attack(recovery)
		return
	var/list/lanes = vazz_blaster_lanes(center, skull_count)
	if(!length(lanes))
		vazz_cancel_attack(recovery)
		return
	for(var/list/lane as anything in lanes)
		if(serial != final_serial)
			return
		if(!vazz_target_ok(aim_target))
			vazz_cancel_attack(recovery)
			return
		vazz_skull_blast(lane[1], lane[2], windup, vazz_damage(VAZZ_BLASTER_DAMAGE))
		SLEEP_CHECK_DEATH(src, stagger)
		if(serial != final_serial)
			return

// --------------------------------------------------------------------------
// Hounds: infected swarm of hounds (inspired by the Hierophant's chasers, see /obj/effect/temp_visual/vazz_hound)
// --------------------------------------------------------------------------

/// Removes every living hound. Safe to call repeatedly (death, deletion).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_clear_hounds()
	for(var/obj/effect/temp_visual/vazz_hound/hound as anything in active_hounds.Copy())
		if(!QDELETED(hound))
			qdel(hound)
	active_hounds.Cut()

/**
 * Gives every infected swarm of hounds its own target.
 *
 * The pool is the fight participants (vazz_combat_candidates) plus the target the attack was aimed at; during a fight outside the territory only that target is used, like for the other directed attacks. vazz_distribute_targets() hands the targets out in turn, so the infected swarm of hounds are spread as evenly as possible: one player gets all of them, two players share them, and so on. The aimed target (the one the rotation chose) is always covered. Returns an empty list if there is nobody to hunt.
 *
 * Arguments:
 * * aim_target - The target of this attack (non-living atoms are ignored).
 * * count - Number of infected swarm of hounds.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_hounds_assign_targets(atom/aim_target, count)
	var/list/pool = list()
	for(var/mob/living/candidate as anything in vazz_combat_candidates())
		if(candidate.stat != DEAD && vazz_target_ok(candidate))
			pool += candidate
	var/mob/living/aim_living
	if(isliving(aim_target))
		var/mob/living/aim_mob = aim_target
		if(aim_mob.stat != DEAD && vazz_target_ok(aim_mob))
			aim_living = aim_mob
			if(vazz_excursion())
				pool = list(aim_living)
			else if(!(aim_living in pool))
				pool += aim_living
	if(!length(pool))
		return list()
	var/list/assigned = vazz_distribute_targets(pool, count)
	if(aim_living && length(assigned) && !(aim_living in assigned))
		assigned[1] = aim_living
	return assigned

/**
 * A spawn cell for one infected swarm of hounds: ahead of the player, to one side of the line of their facing.
 *
 * Tries the wanted distance and side offset first and then shrinks them step by step, so a infected swarm of hounds still appears in a narrow space.
 * A cell must be free ground, in line of sight of the target and at least VAZZ_HOUND_MIN_SPAWN_DISTANCE away, so a infected swarm of hounds never appears on the player.
 * If nothing fits ahead, the cells behind the player are tried as a last resort. Returns null if there is no usable cell.
 *
 * Arguments:
 * * victim - The assigned target.
 * * side - 1 for the left side of the facing direction, -1 for the right.
 * * pair_index - 0 for the first pair, 1 for the second (it appears further ahead).
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_hound_spawn_turf(mob/living/victim, side, pair_index)
	var/turf/victim_turf = get_turf(victim)
	if(!victim_turf)
		return null
	var/face = victim.dir || dir
	var/forward_x = (face & EAST) ? 1 : ((face & WEST) ? -1 : 0)
	var/forward_y = (face & NORTH) ? 1 : ((face & SOUTH) ? -1 : 0)
	// The left-hand normal of the facing direction.
	var/side_x = -forward_y * side
	var/side_y = forward_x * side
	var/base_distance = VAZZ_HOUND_SPAWN_DISTANCE + pair_index * VAZZ_HOUND_PAIR_SPACING
	for(var/direction in list(1, -1))
		for(var/distance_shrink in 0 to base_distance - VAZZ_HOUND_MIN_SPAWN_DISTANCE)
			var/distance = base_distance - distance_shrink
			for(var/side_shrink in 0 to VAZZ_HOUND_SPAWN_SIDE - 1)
				var/offset = VAZZ_HOUND_SPAWN_SIDE - side_shrink
				var/turf/candidate = locate(victim_turf.x + forward_x * distance * direction + side_x * offset, victim_turf.y + forward_y * distance * direction + side_y * offset, victim_turf.z)
				if(!candidate || candidate.density || islava(candidate) || ischasm(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE))
					continue
				if(get_dist(candidate, victim_turf) < VAZZ_HOUND_MIN_SPAWN_DISTANCE || !vazz_line_clear(candidate, victim_turf))
					continue
				return candidate
	return null

/**
 * The hounds attack: Vazz summons infected swarm of hounds that hunt the players.
 *
 * Normal mode summons VAZZ_HOUNDS_COUNT infected swarm of hounds, hard mode VAZZ_HOUNDS_COUNT_ENRAGED (two staggered pairs). Every infected swarm of hounds gets its own target through vazz_hounds_assign_targets() and keeps it. The targets are marked at the start (when there are several players), and the infected swarm of hounds appear VAZZ_HOUNDS_WINDUP later ahead of the player's facing at that moment, in pairs on opposite sides of it, and lie still for VAZZ_HOUND_EMERGE_TIME before they start to crawl.
 *
 * Vazz is busy only for the summoning (windup, the stagger between the pairs and the recovery); the infected swarm of hounds live on their own and are bound to the lifetime and range limits of /obj/effect/temp_visual/vazz_hound. The lock is a plain timestamp (vazz_lock_state), so it expires even if something goes wrong. If no infected swarm of hounds can appear, the attack is cancelled the same way as the other directed attacks.
 *
 * Arguments:
 * * aim_target - The target this attack was aimed at.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_hounds_attack(atom/aim_target)
	var/hound_count = enraged ? VAZZ_HOUNDS_COUNT_ENRAGED : VAZZ_HOUNDS_COUNT
	var/windup = vazz_time(VAZZ_HOUNDS_WINDUP)
	var/stagger = vazz_time(VAZZ_HOUNDS_STAGGER)
	var/recovery = vazz_time(VAZZ_HOUNDS_RECOVERY)
	var/step_time = max(VAZZ_HOUND_MIN_STEP_TIME, vazz_time(VAZZ_HOUND_STEP_TIME))
	var/damage = vazz_damage(VAZZ_HOUND_DAMAGE)
	var/list/assigned = vazz_hounds_assign_targets(aim_target, hound_count)
	if(!length(assigned))
		vazz_cancel_attack(recovery)
		return
	// Plans: (target, side, pair index). The n-th infected swarm of hounds of one target takes alternating sides, so a target's pair closes in from both sides.
	var/list/plans = list()
	var/list/count_per_target = list()
	var/list/first_side = list()
	var/last_pair = 0
	for(var/mob/living/victim as anything in assigned)
		var/uid = victim.UID()
		if(isnull(first_side[uid]))
			first_side[uid] = prob(50) ? 1 : -1
		var/index = count_per_target[uid] || 0
		count_per_target[uid] = index + 1
		var/pair_index = round(index / 2)
		last_pair = max(last_pair, pair_index)
		plans += list(list(victim, (index % 2) ? -first_side[uid] : first_side[uid], pair_index))
	var/summon_time = windup + stagger * last_pair
	vazz_lock_state(summon_time + recovery, recovery)
	vazz_pose("vazz_blasters", summon_time)
	playsound(src, 'sound/misc/demon_attack1.ogg', 150, TRUE)
	visible_message(span_warning("Земля вокруг [declent_ru(GENITIVE)] шевелится. Из-под неё тянется зараженный рой преследователей!"))
	var/list/announced = list()
	for(var/mob/living/victim as anything in assigned)
		if(victim in announced)
			continue
		announced += victim
		vazz_announce_target(victim)
	var/serial = final_serial
	SLEEP_CHECK_DEATH(src, windup)
	var/summoned = 0
	for(var/wave in 0 to last_pair)
		if(wave > 0)
			SLEEP_CHECK_DEATH(src, stagger)
		if(serial != final_serial)
			return
		for(var/list/plan as anything in plans)
			if(plan[3] != wave)
				continue
			var/mob/living/victim = plan[1]
			// The target may have become invalid during the windup; it is not replaced (assignments are not shuffled mid-attack).
			if(QDELETED(victim) || victim.stat == DEAD || !vazz_target_ok(victim))
				continue
			var/turf/spawn_turf = vazz_hound_spawn_turf(victim, plan[2], wave)
			if(!spawn_turf)
				continue
			new /obj/effect/temp_visual/vazz_hound(spawn_turf, src, victim, step_time, damage)
			summoned++
	if(!summoned)
		vazz_cancel_attack(recovery)

// --------------------------------------------------------------------------
// Arena (below 50% health)
// --------------------------------------------------------------------------

/// Removes the arena barriers. Safe to call repeatedly.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_clear_arena()
	for(var/obj/effect/temp_visual/drakewall/vazz/wall as anything in arena_walls)
		if(!QDELETED(wall))
			qdel(wall)
	arena_walls = list()
	// Escape tracking belongs to a single arena. The rage is ended here as well, so it cannot outlive the arena or Vazz
	// (this proc runs on arena end, on death, on deletion and before every new arena).
	arena_participants.Cut()
	arena_escape_used = FALSE
	vazz_escape_rage_end()
	// Delayed lightning from the previous arena is cancelled through the arena serial number, and its telegraphs are removed.
	arena_serial++
	for(var/obj/effect/temp_visual/thunderbolt_targeting/telegraph as anything in thunder_telegraphs)
		if(!QDELETED(telegraph))
			qdel(telegraph)
	thunder_telegraphs.Cut()

/// Living targets inside the arena (except Vazz himself, other bosses and creatures of his faction).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_targets(turf/center)
	var/list/arena_targets = list()
	for(var/turf/arena_turf in RANGE_TURFS(VAZZ_ARENA_RADIUS, center))
		for(var/mob/living/L in arena_turf)
			if(L == src || L.stat == DEAD || !vazz_can_harm(L))
				continue
			arena_targets += L
	return arena_targets

/// Free cells of the arena interior: no lava, chasm or obstacle (mobs do not count).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_free_cells(turf/center)
	var/list/cells = list()
	for(var/turf/arena_turf in RANGE_TURFS(VAZZ_ARENA_RADIUS, center))
		if(islava(arena_turf) || ischasm(arena_turf) || arena_turf.is_blocked_turf(exclude_mobs = TRUE))
			continue
		cells += arena_turf
	return cells

/**
 * Vazz takes position in front of the arena.
 *
 * He stands on the cell just beyond the barrier ring that is closest to his current position. If he is already outside the ring, he stays where he is.
 *
 * Arguments:
 * * center - Center of the arena.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_take_post(turf/center)
	if(get_dist(src, center) > VAZZ_ARENA_RADIUS + 1)
		face_atom(center)
		return
	var/post_radius = VAZZ_ARENA_RADIUS + 2
	var/turf/best_turf
	var/best_dist = INFINITY
	for(var/turf/candidate in RANGE_TURFS(post_radius, center) - RANGE_TURFS(post_radius - 1, center))
		if(candidate.density || islava(candidate) || ischasm(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		var/candidate_dist = get_dist(src, candidate)
		if(candidate_dist < best_dist)
			best_dist = candidate_dist
			best_turf = candidate
	if(best_turf)
		vazz_blink(best_turf)
	face_atom(center)

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_skull_shoot(obj/effect/vazz_beam_anchor/skull/skull, turf/aim_turf, list/flights, leave_after = TRUE)
	if(QDELETED(src) || stat == DEAD || QDELETED(skull))
		return
	for(var/list/flight as anything in flights)
		vazz_shoot_projectile(skull, aim_turf, flight[1])
	if(leave_after)
		skull.leave()

/**
 * A skull that fires projectiles.
 *
 * The trajectory of every projectile of the volley is shown in advance (a thin line each, not a wide laser beam) and the projectiles are slow. Only projectiles that can actually fly are shown and fired (see vazz_trace_volley); if none can, there is no skull.
 *
 * Arguments:
 * * skull_turf - Turf where the skull appears.
 * * aim_turf - Turf the skull aims at.
 * * charge - Time between the telegraph and the first volley.
 * * angles - Angle offsets of the projectiles of one volley.
 * * shots - Number of volleys in a row.
 * * shot_delay - Delay between volleys.
 * * range - Length of the shown line in cells.
 * * flights - An already planned volley (see vazz_plan_fan). If not given, it is planned here.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_skull_bolts(turf/skull_turf, turf/aim_turf, charge, list/angles, shots = 1, shot_delay = 0, range = VAZZ_BLASTER_RANGE, list/flights)
	var/skull_angle = get_angle(skull_turf, aim_turf)
	if(!flights)
		flights = vazz_trace_volley(skull_turf, skull_angle, angles, range, clamp(get_dist(skull_turf, aim_turf), 1, VAZZ_BOLT_MIN_FLIGHT))
	if(!length(flights))
		return
	var/obj/effect/vazz_beam_anchor/skull/skull = vazz_new_anchor(skull_turf, charge + shots * shot_delay + VAZZ_SKULL_LEAVE_TIME + 1 SECONDS, /obj/effect/vazz_beam_anchor/skull)
	skull.appear(skull_angle)
	vazz_draw_bolt_paths(skull_turf, flights, charge)
	for(var/shot in 1 to shots)
		addtimer(CALLBACK(src, PROC_REF(vazz_skull_shoot), skull, aim_turf, flights, shot == shots), charge + (shot - 1) * shot_delay)

/// A wave of beams: skulls on the arena boundary aim at those inside.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_blaster_wave(list/skull_spots, list/arena_targets)
	var/skull_count = VAZZ_ARENA_BLASTERS + (enraged ? 1 : 0)
	var/windup = vazz_time(VAZZ_ARENA_BLASTER_WINDUP)
	for(var/mob/living/victim as anything in vazz_distribute_targets(arena_targets, skull_count))
		vazz_announce_target(victim, length(arena_targets))
		vazz_skull_blast(pick(skull_spots), get_turf(victim), windup, vazz_damage(VAZZ_ARENA_BLASTER_DAMAGE))

/// A wave of projectiles: skulls on the arena boundary fire wide fans.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_bolt_wave(list/skull_spots, list/arena_targets)
	var/skull_count = VAZZ_ARENA_BOLT_SKULLS + (enraged ? 1 : 0)
	var/charge = vazz_time(VAZZ_ARENA_BOLT_CHARGE)
	var/list/angles = list(-20, -10, 0, 10, 20)
	if(enraged)
		angles = list(-30, -20, -10, 0, 10, 20, 30)
	for(var/mob/living/victim as anything in vazz_distribute_targets(arena_targets, skull_count))
		var/turf/aim_turf = get_turf(victim)
		if(!aim_turf)
			continue
		// The skull stands where most of the fan can fly: fans from a spot next to the barrier would hit it at once.
		var/list/plan = vazz_plan_fan(aim_turf, angles, VAZZ_BLASTER_RANGE, skull_spots)
		if(plan)
			vazz_skull_bolts(plan[1], aim_turf, charge, angles, flights = plan[2])

/**
 * Barrage fire.
 *
 * On one side of the arena every row gets a skull, except a strip of safe rows. Each skull shows a line along its row and fires a series of projectiles along it. The player has to stand in the safe strip (there are no lines there): the projectiles fly past.
 *
 * Arguments:
 * * center - Center of the arena.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_barrage_wave(turf/center)
	var/vertical = prob(50)
	var/forward = prob(50)
	var/safe_width = enraged ? VAZZ_ARENA_SAFE_WIDTH_ENRAGED : VAZZ_ARENA_SAFE_WIDTH
	var/safe_start = rand(-VAZZ_ARENA_RADIUS, VAZZ_ARENA_RADIUS - safe_width + 1)
	var/charge = vazz_time(VAZZ_ARENA_BARRAGE_CHARGE)
	var/edge = VAZZ_ARENA_RADIUS
	var/side = forward ? -edge : edge
	for(var/offset in -VAZZ_ARENA_RADIUS to VAZZ_ARENA_RADIUS)
		if(offset >= safe_start && offset < safe_start + safe_width)
			continue
		var/turf/from_turf
		var/turf/to_turf
		if(vertical)
			from_turf = locate(center.x + offset, center.y + side, center.z)
			to_turf = locate(center.x + offset, center.y - side, center.z)
		else
			from_turf = locate(center.x + side, center.y + offset, center.z)
			to_turf = locate(center.x - side, center.y + offset, center.z)
		if(!from_turf || !to_turf || from_turf.density || from_turf.is_blocked_turf(exclude_mobs = TRUE))
			continue
		vazz_skull_bolts(from_turf, to_turf, charge, list(0), VAZZ_ARENA_BARRAGE_BURST, VAZZ_ARENA_BARRAGE_DELAY, VAZZ_ARENA_BARRAGE_RANGE)

// --------------------------------------------------------------------------
// Arena escape. Players who were inside the arena once its preparation ended are remembered. If one of them is later
// found outside the barrier (or on another Z level) alive, Vazz retaliates once per arena, in the spirit of the dragon's
// arena_escape_enrage. Deaths and deletions are not escapes. The barriers are not touched: escaping stays possible.
// --------------------------------------------------------------------------

/// Living players inside the barrier. Taken once, right after the arena preparation is over.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_snapshot(turf/center)
	var/list/result = list()
	for(var/mob/living/L as anything in vazz_arena_targets(center))
		if(L.client)
			result += L
	return result

/// The first participant who is alive and has left the arena (outside the barrier ring or on another Z level), or null.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_find_escapee(turf/center)
	for(var/mob/living/participant as anything in arena_participants)
		// A dead or deleted participant has not escaped.
		if(QDELETED(participant) || participant.stat == DEAD)
			continue
		var/turf/participant_turf = get_turf(participant)
		if(!participant_turf)
			continue
		if(participant_turf.z != center.z || get_dist(participant_turf, center) > VAZZ_ARENA_RADIUS + 1)
			return participant
	return null

/**
 * Looks for an escape and, if there is one, runs the retaliation (once per arena).
 *
 * Returns TRUE if the retaliation ran. The caller must check that Vazz is still alive afterwards.
 *
 * Arguments:
 * * center - Center of the arena.
 * * token - arena_serial of the arena this check belongs to.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_escape_check(turf/center, token)
	if(arena_escape_used || !length(arena_participants) || token != arena_serial)
		return FALSE
	var/mob/living/escapee = vazz_arena_find_escapee(center)
	if(!escapee)
		return FALSE
	vazz_arena_escape_enrage(center, escapee, token)
	return TRUE

/**
 * Waits for the given time in short steps and watches for an escape.
 *
 * If the retaliation ran, the rest of the wait is dropped (it has already taken far longer than the wave period). Returns FALSE if Vazz died or was deleted.
 *
 * Arguments:
 * * duration - Time to wait.
 * * center - Center of the arena.
 * * token - arena_serial of the arena this wait belongs to.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_wait(duration, turf/center, token)
	var/wait_end = world.time + duration
	while(world.time < wait_end)
		sleep(min(VAZZ_ARENA_ESCAPE_TICK, wait_end - world.time))
		if(QDELETED(src) || stat == DEAD)
			return FALSE
		if(vazz_arena_escape_check(center, token))
			return !(QDELETED(src) || stat == DEAD)
	return TRUE

/// The retaliation pauses the waves, so the lock, the shield and the next-arena time move later by the same amount.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_extend(duration)
	vazz_lock_state(max(busy_until - world.time, 0) + duration, vazz_time(VAZZ_ARENA_RECOVERY))
	if(world.time < arena_shield_until)
		arena_shield_until += duration
	arena_ready_at += duration

/// Temporary rage of the retaliation: a red glow, more light and faster movement. Always ended by vazz_escape_rage_end().
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_escape_rage_start()
	if(escape_rage_active)
		return
	escape_rage_active = TRUE
	escape_saved_move_delay = move_to_delay
	move_to_delay = max(1, move_to_delay / 2)
	add_atom_colour(rgb(255, 60, 40), TEMPORARY_COLOUR_PRIORITY)
	set_light(VAZZ_ESCAPE_LIGHT_RANGE, 2)

/// Restores everything vazz_escape_rage_start() changed. Safe to call repeatedly.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_escape_rage_end()
	if(!escape_rage_active)
		return
	escape_rage_active = FALSE
	move_to_delay = escape_saved_move_delay
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY)
	set_light(initial(light_range), initial(light_power))

/**
 * Drake-style retaliation against a player who escaped the arena.
 *
 * Runs at most once per arena, and only for a participant who left alive. The waves pause while it lasts: Vazz flares up, heals a little and moves faster; after a short delay skull lanes (the blasters formation) and then skull fans are fired at the escapee's position. The temporary rage is restored at the end. It deliberately never calls enrage(): hard mode is not entered.
 *
 * The sequence takes a known time, so the lock, the shield and the next-arena time are shifted by it up front (vazz_arena_extend); everything is guarded by the arena serial number and by death checks, and all delayed skull shots resolve before this proc returns.
 *
 * Arguments:
 * * center - Center of the arena.
 * * escapee - The participant who escaped.
 * * token - arena_serial of the arena this retaliation belongs to.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_escape_enrage(turf/center, mob/living/escapee, token)
	if(QDELETED(src) || stat == DEAD || arena_escape_used || token != arena_serial)
		return
	arena_escape_used = TRUE
	var/windup = vazz_time(VAZZ_BLASTER_WINDUP)
	var/stagger = vazz_time(VAZZ_BLASTER_STAGGER)
	var/fan_charge = vazz_time(VAZZ_ARENA_BOLT_CHARGE)
	var/duration = VAZZ_ARENA_ESCAPE_DELAY + (VAZZ_ARENA_ESCAPE_LANES - 1) * stagger + windup + VAZZ_FIRE_TIME + fan_charge + 7
	vazz_arena_extend(duration)
	vazz_pose("vazz_arena_bloody", duration)
	visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] вспыхивает багровым светом, пока его раны затягиваются!"))
	say("Далеко собрался?!")
	playsound(src, 'sound/misc/demon_attack1.ogg', 200, TRUE)
	for(var/mob/M in range(10, center))
		if(M.client)
			shake_camera(M, 4, 3)
	if(!QDELETED(escapee))
		to_chat(escapee, span_userdanger("Вы покинули арену. Вазз в ярости!"))
	var/heal = min(round(maxHealth * VAZZ_ARENA_ESCAPE_HEAL_FRACTION), maxHealth - health)
	if(heal > 0)
		adjustHealth(-heal)
	vazz_escape_rage_start()
	SLEEP_CHECK_DEATH(src, VAZZ_ARENA_ESCAPE_DELAY)

	// First part: lanes of skull beams over the escapee's position (the formation is fixed now and shown for the whole windup).
	var/turf/aim_turf = get_turf(escapee)
	if(token == arena_serial && !QDELETED(escapee) && escapee.stat != DEAD && aim_turf && aim_turf.z == z)
		var/list/lanes = vazz_blaster_lanes(aim_turf, VAZZ_ARENA_ESCAPE_LANES)
		for(var/list/lane as anything in lanes)
			vazz_skull_blast(lane[1], lane[2], windup, vazz_damage(VAZZ_BLASTER_DAMAGE))
			SLEEP_CHECK_DEATH(src, stagger)
		if(length(lanes))
			// Let the last beam fire before the fans start.
			SLEEP_CHECK_DEATH(src, max(windup - stagger, 0) + VAZZ_FIRE_TIME)

		// Second part: skulls around the escapee fire wide fans of slow projectiles.
		aim_turf = get_turf(escapee)
		if(token == arena_serial && !QDELETED(escapee) && escapee.stat != DEAD && aim_turf && aim_turf.z == z)
			var/list/angles = list(-20, -10, 0, 10, 20)
			if(enraged)
				angles = list(-30, -20, -10, 0, 10, 20, 30)
			for(var/i in 1 to VAZZ_ARENA_ESCAPE_FAN_SKULLS)
				var/list/plan = vazz_plan_fan(aim_turf, angles, VAZZ_BLASTER_RANGE)
				if(plan)
					vazz_skull_bolts(plan[1], aim_turf, fan_charge, angles, flights = plan[2])
			// The volleys are fired by timers: wait until they are gone before the rage ends and the waves resume.
			SLEEP_CHECK_DEATH(src, fan_charge + 2)
	vazz_escape_rage_end()

/**
 * The arena attack.
 *
 * Shield on, barrier ring, skulls on the inner edge, waves of blasters, projectiles and barrage fire (plus lightning): 6 waves in normal mode, 8 in hard mode. In normal mode there is one arena, after which the second phase starts; in hard mode the arena repeats, with VAZZ_ARENA_DOWNTIME after each one has finished. A participant who leaves the arena alive triggers a one-time retaliation (vazz_arena_escape_enrage).
 *
 * Arguments:
 * * aim_target - The target the arena is built around.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_arena_attack(atom/aim_target)
	if(final_active || vazz_on_station())
		return // Never during the final phase. On the station the barriers would trap bystanders (both also cover manual control).
	var/turf/center = get_turf(aim_target)
	if(!center || center.z != z)
		return
	// Normal mode: one arena (6 waves) — the turning point of the fight. Hard mode: 8 waves, repeating with a guaranteed downtime.
	var/waves = enraged ? VAZZ_ARENA_WAVES_ENRAGED : VAZZ_ARENA_WAVES_NORMAL
	var/wave_period = vazz_time(VAZZ_ARENA_WAVE_PERIOD)
	var/recovery = vazz_time(VAZZ_ARENA_RECOVERY)
	var/total_time = VAZZ_ARENA_SETUP + waves * wave_period + recovery
	if(isliving(aim_target))
		var/mob/living/arena_opponent = aim_target
		if(vazz_valid_combat_target(arena_opponent))
			combat_resume_until = max(combat_resume_until, world.time + total_time + VAZZ_COMBAT_REACQUIRE_GRACE)
	vazz_lock_state(total_time, recovery)
	// The second phase starts after the arena (see vazz_choose_attack).
	var/first_arena = !phase_two
	vazz_pose("vazz_arena_bloody", total_time - recovery)
	// The cooldown starts with the arena, so it already contains the whole encounter (setup, waves and recovery,
	// total_time): the next arena is available VAZZ_ARENA_DOWNTIME after the arena has finished. The downtime is not scaled by vazz_time().
	// The escape retaliation moves this time later by the length of its pause (see vazz_arena_extend).
	arena_ready_at = world.time + total_time + VAZZ_ARENA_DOWNTIME

	// First take position in front of the arena (not inside it), then build the ring.
	vazz_arena_take_post(center)
	vazz_shield_on(total_time)

	var/list/ring_turfs = RANGE_TURFS(VAZZ_ARENA_RADIUS + 1, center) - RANGE_TURFS(VAZZ_ARENA_RADIUS, center)
	vazz_clear_arena()
	// Captured after vazz_clear_arena(), which starts a new serial number: marks everything that belongs to THIS arena.
	var/token = arena_serial
	for(var/turf/ring_turf in ring_turfs)
		if(ring_turf.density || ring_turf == get_turf(src))
			continue
		arena_walls += new /obj/effect/temp_visual/drakewall/vazz(ring_turf)
	// The skulls stand on the inner edge of the arena (not on the barriers) so that projectiles are not born inside a wall.
	var/list/skull_spots = list()
	for(var/turf/edge_turf in RANGE_TURFS(VAZZ_ARENA_RADIUS, center) - RANGE_TURFS(VAZZ_ARENA_RADIUS - 1, center))
		if(edge_turf.density || edge_turf.is_blocked_turf(exclude_mobs = TRUE))
			continue
		skull_spots += edge_turf
	if(!length(skull_spots))
		vazz_clear_arena()
		vazz_shield_off()
		vazz_pose_clear()
		vazz_lock_state(0) // there will be no arena: do not keep Vazz busy for nothing
		arena_ready_at = world.time + VAZZ_ARENA_DOWNTIME // no arena happened: retry later, but do not retry every tick
		return

	visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] поднимает руку. Свет вокруг смыкается в кольцо, а его самого окутывает щит."))
	vazz_speak(100)
	for(var/mob/M in range(10, center))
		if(M.client)
			shake_camera(M, 4, 3)
	SLEEP_CHECK_DEATH(src, VAZZ_ARENA_SETUP) // time to understand what is going on
	if(token != arena_serial)
		return // The arena was cancelled (vazz_clear_arena).

	// Whoever is inside once the preparation is over is a participant: only they can trigger the escape retaliation.
	arena_participants = vazz_arena_snapshot(center)

	for(var/wave in 1 to waves)
		if(token != arena_serial)
			return
		// An escape right at the wave boundary must be noticed before the "nobody is left inside" check below.
		vazz_arena_escape_check(center, token)
		if(QDELETED(src) || stat == DEAD)
			return
		var/list/arena_targets = vazz_arena_targets(center)
		if(!length(arena_targets))
			break // nobody is left inside
		switch(wave % 3)
			if(1)
				vazz_arena_blaster_wave(skull_spots, arena_targets)
				if(enraged)
					vazz_arena_thunder_wave(arena_targets, VAZZ_THUNDER_COUNT, center)
			if(2)
				vazz_arena_bolt_wave(skull_spots, arena_targets)
				vazz_arena_thunder_wave(arena_targets, enraged ? VAZZ_THUNDER_COUNT_ENRAGED : VAZZ_THUNDER_COUNT, center)
			if(0)
				vazz_arena_barrage_wave(center)
		// Wait for the next wave, watching for an escape (the retaliation may pause the waves).
		if(!vazz_arena_wait(wave_period, center, token))
			return

	vazz_arena_escape_check(center, token)
	if(QDELETED(src) || stat == DEAD || token != arena_serial)
		return
	vazz_clear_arena()
	vazz_shield_off()
	vazz_pose_clear()
	phase_two = TRUE
	vazz_lock_state(recovery, recovery)
	combat_resume_until = max(combat_resume_until, world.time + VAZZ_COMBAT_REACQUIRE_GRACE)
	vazz_reacquire_nearby_target()
	if(first_arena)
		visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] опускает руку. Щит гаснет. Он больше не собирается отступать."))
		vazz_speak(100)

// --------------------------------------------------------------------------
// Blood Leap (outside the arena). The landing turf and orb positions are chosen once; while invisible and
// non-solid, Vazz launches white orbs that form a crossing beam web. He is not invulnerable during the flight.
// --------------------------------------------------------------------------

/// A free turf for the landing: the target's own turf if possible, otherwise the nearest free turf within two cells. Never rock, lava, a chasm, space or an obstacle.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_landing_turf(turf/aim_turf)
	var/turf/best_turf
	var/best_dist = INFINITY
	for(var/turf/candidate in RANGE_TURFS(2, aim_turf))
		if(candidate.density || islava(candidate) || ischasm(candidate) || isspaceturf(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		var/candidate_dist = get_dist(candidate, aim_turf)
		if(candidate_dist < best_dist)
			best_dist = candidate_dist
			best_turf = candidate
	return best_turf

/**
 * Picks up to eight clear orb positions around the landing point. When a fixed point is blocked, a nearby clear point is used.
 * The positions are computed once before takeoff and never follow players.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_orb_turfs(turf/landing)
	var/list/orb_turfs = list()
	var/list/orb_offsets = list(
		list(0, VAZZ_LEAP_ORB_RADIUS),
		list(round(VAZZ_LEAP_ORB_RADIUS * 0.7), round(VAZZ_LEAP_ORB_RADIUS * 0.7)),
		list(VAZZ_LEAP_ORB_RADIUS, 0),
		list(round(VAZZ_LEAP_ORB_RADIUS * 0.7), -round(VAZZ_LEAP_ORB_RADIUS * 0.7)),
		list(0, -VAZZ_LEAP_ORB_RADIUS),
		list(-round(VAZZ_LEAP_ORB_RADIUS * 0.7), -round(VAZZ_LEAP_ORB_RADIUS * 0.7)),
		list(-VAZZ_LEAP_ORB_RADIUS, 0),
		list(-round(VAZZ_LEAP_ORB_RADIUS * 0.7), round(VAZZ_LEAP_ORB_RADIUS * 0.7)),
	)
	for(var/list/offset as anything in orb_offsets)
		var/turf/node = locate(landing.x + offset[1], landing.y + offset[2], landing.z)
		if(!node || node.density || islava(node) || ischasm(node) || isspaceturf(node) || node.is_blocked_turf(exclude_mobs = TRUE) || (node in orb_turfs))
			node = vazz_pick_turf_around(landing, VAZZ_LEAP_ORB_RADIUS - 2, VAZZ_LEAP_ORB_RADIUS, TRUE)
		if(node && !islava(node) && !ischasm(node) && !isspaceturf(node) && !node.is_blocked_turf(exclude_mobs = TRUE) && !(node in orb_turfs))
			orb_turfs += node
	return orb_turfs

/**
 * Builds a star-web from the orb positions. Each orb connects to the third position ahead, producing crossing chords
 * rather than a single plus-shaped attack. The same stored paths are used for warning and damage.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_build_web(list/orb_turfs, list/figures, list/danger)
	var/orb_count = length(orb_turfs)
	if(orb_count < 4)
		return
	var/connect_offset = max(2, round(orb_count / 2) - 1)
	var/line_count = orb_count == 4 ? 2 : orb_count
	for(var/i in 1 to line_count)
		var/other_index = ((i - 1 + connect_offset) % orb_count) + 1
		if(other_index == i)
			continue
		var/turf/start = orb_turfs[i]
		var/turf/end = orb_turfs[other_index]
		if(!start || !end || start == end)
			continue
		vazz_add_lance(figures, danger, start, end, get_dist(start, end), /obj/effect/vazz_beam_anchor/vazz_star)

/// Launches one white orb from Vazz's takeoff point to each fixed node around the landing zone.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_launch_orbs(turf/origin, list/orb_turfs, travel_time, lifetime)
	if(!origin)
		return
	for(var/turf/node as anything in orb_turfs)
		var/flight_x = (node.x - origin.x) * world.icon_size
		var/flight_y = (node.y - origin.y) * world.icon_size
		leap_effects += new /obj/effect/temp_visual/vazz_leap_orb(origin, lifetime, flight_x, flight_y, travel_time)

/// Vazz leaves the battlefield: faded out, non-solid and unclickable. Nothing here makes him immune to damage.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_hide(fade_time)
	leaping = TRUE
	leap_saved_alpha = alpha
	leap_saved_mouse_opacity = mouse_opacity
	ADD_TRAIT(src, TRAIT_UNDENSE, VAZZ_LEAP_TRAIT)
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	walk(src, 0)
	animate(src, alpha = 0, time = fade_time)

/// Vazz is back: visible, solid and clickable again. Safe to call at any time.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_show()
	if(!leaping)
		return
	leaping = FALSE
	REMOVE_TRAIT(src, TRAIT_UNDENSE, VAZZ_LEAP_TRAIT)
	mouse_opacity = leap_saved_mouse_opacity
	animate(src, alpha = leap_saved_alpha, time = 0, flags = ANIMATION_END_NOW)
	alpha = leap_saved_alpha

/// Ends a leap that was cut short (death, deletion, an unusable landing): Vazz is visible and solid again, the markers are gone and nothing of that leap can continue.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_abort()
	leap_token++
	vazz_leap_show()
	for(var/obj/effect/temp_visual/leap_effect as anything in leap_effects)
		if(!QDELETED(leap_effect))
			qdel(leap_effect)
	leap_effects.Cut()

/**
 * Compact impact on landing. The crossing beam web is the leap's main area attack; this hit only punishes anyone
 * remaining in the immediate landing zone.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_leap_slam(turf/landing)
	vazz_tremor()
	playsound(landing, 'sound/effects/meteorimpact.ogg', 200, TRUE)
	var/list/already_hit = list()
	for(var/turf/hit_turf in RANGE_TURFS(VAZZ_LEAP_CORE_RADIUS, landing))
		for(var/mob/living/victim in hit_turf)
			if(!vazz_hit(victim, vazz_damage(VAZZ_LEAP_CORE_DAMAGE), BRUTE, already_hit, "Вазз обрушивается на вас!"))
				continue
			if(hit_turf == landing)
				victim.throw_at(get_edge_target_turf(landing, get_dir(landing, victim) || pick(GLOB.alldirs)), VAZZ_LEAP_THROW_RANGE, 1.3, src)

/**
 * Blood Leap.
 *
 * Vazz picks a landing turf and eight orb positions once. After the warning he disappears; white orbs travel to
 * those positions and connect into a crossing web of beams. The beam paths are fixed and telegraphed before they fire.
 * Vazz then lands with a compact impact. Never used during the arena.
 *
 * If Vazz dies or is deleted at any point, vazz_leap_abort() (called from death and Destroy) makes sure he is visible again and the markers are removed, and the sleeping steps below never run again.
 *
 * Arguments:
 * * aim_target - The target the landing is chosen next to.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_blood_leap_attack(atom/aim_target)
	if(final_active || leaping || length(arena_walls) || world.time < arena_shield_until)
		return
	var/turf/aim_turf = get_turf(aim_target)
	if(!aim_turf || aim_turf.z != z)
		return
	var/turf/landing = vazz_leap_landing_turf(aim_turf)
	var/turf/takeoff_turf = get_turf(src)
	if(!landing || !takeoff_turf)
		vazz_cancel_attack()
		return
	var/warning = vazz_time(VAZZ_LEAP_WARNING)
	var/orb_travel = vazz_time(VAZZ_LEAP_ORB_TRAVEL)
	var/web_windup = vazz_time(VAZZ_LEAP_WEB_WINDUP)
	var/air_time = orb_travel + web_windup
	var/takeoff_time = min(vazz_time(VAZZ_LEAP_TAKEOFF_TIME), air_time)
	var/recovery = vazz_time(VAZZ_LEAP_RECOVERY)
	vazz_lock_state(warning + air_time + recovery, recovery)
	leap_ready_at = world.time + VAZZ_LEAP_COOLDOWN
	var/token = ++leap_token
	// The orb positions and all beam paths are fixed before the warning; they never chase players.
	var/list/orb_turfs = vazz_leap_orb_turfs(landing)
	var/list/web_figures = list()
	var/list/web_danger = list()
	vazz_leap_build_web(orb_turfs, web_figures, web_danger)
	var/marker_time = warning + air_time + 1 SECONDS
	leap_effects = list(new /obj/effect/temp_visual/dragon_swoop/vazz_landing(landing, marker_time))
	face_atom(landing)
	visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] припадает к земле перед прыжком!"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	for(var/mob/living/player as anything in vazz_clients_near(landing, VAZZ_LEAP_ORB_RADIUS + 1))
		to_chat(player, span_userdanger("Вазз прыгнет к метке. Во время прыжка белые сферы создадут пересекающиеся лучи — не стойте на их линиях!"))
	SLEEP_CHECK_DEATH(src, warning)
	if(token != leap_token)
		return
	// Takeoff: Vazz disappears while the white orbs fly to their stored positions.
	vazz_leap_hide(takeoff_time)
	playsound(src, 'sound/effects/bamf.ogg', 100, TRUE)
	vazz_leap_launch_orbs(takeoff_turf, orb_turfs, orb_travel, orb_travel + web_windup + 2 SECONDS)
	SLEEP_CHECK_DEATH(src, orb_travel)
	if(token != leap_token)
		return
	// The orbs have reached their points: show the crossing web, then fire it once.
	if(length(web_figures))
		if(!vazz_telegraph_and_fire(web_figures, web_danger, web_windup, vazz_damage(VAZZ_LEAP_WEB_DAMAGE)))
			return
	else
		SLEEP_CHECK_DEATH(src, web_windup)
	if(token != leap_token)
		return
	var/turf/touchdown = vazz_safe_landing(landing)
	if(landing.density || !touchdown)
		// The stored turf became unusable (rock appeared, or he was moved to another level): stay where he is.
		vazz_leap_abort()
		vazz_cancel_attack()
		return
	forceMove(touchdown)
	vazz_leap_show()
	vazz_leap_slam(landing) // the slam stays where it was telegraphed
	leap_effects.Cut() // the marker and orbs expire by themselves

// --------------------------------------------------------------------------
// Final attack: Shadow Bubblegum
//
// Owed (final_pending) once health drops to VAZZ_FINAL_HEALTH_FRACTION. An AI Vazz starts it against a player, never on
// the station. The final phase ends in one of four ways:
// - every participant is defeated: spent, Vazz heals, defeated participants are sent to the station or, in hard mode, killed;
// - one participant is defeated while others remain: the encounter continues against the remaining participants;
// - the companion is destroyed: spent, no reward;
// - all participants escape alive: Vazz restores 2000 health and may summon the shadow again after the retry cooldown.
// A single escape never interrupts the fight while another participant remains.
// While it runs, Shadow Bubblegum fights autonomously on its own attack cooldown. Vazz stays stationary and invulnerable,
// supporting it with skull blasters, hounds and cross discharges; he does not use charge, teleport, arena or Blood Leap.
// --------------------------------------------------------------------------

/// Marks the final attack as owed once health is low enough.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_check_threshold()
	if(final_available && health <= maxHealth * VAZZ_FINAL_HEALTH_FRACTION)
		final_pending = TRUE

/// The player behind an attack target: the mob itself, or whoever drives the vehicle.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_player_of(atom/aim_target)
	if(isliving(aim_target))
		return aim_target
	if(ismecha(aim_target))
		var/obj/mecha/mech = aim_target
		return mech.occupant
	if(isspacepod(aim_target))
		var/obj/spacepod/pod = aim_target
		return pod.pilot
	return null

/// Whether the final attack can be started against this mob.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_valid_opponent(mob/living/L)
	if(QDELETED(L) || !L.client || L.stat == DEAD || L.InCritical() || !vazz_can_harm(L))
		return FALSE
	var/turf/L_turf = get_turf(L)
	return L_turf && L_turf.z == z && !is_station_level(L_turf.z) && get_dist(src, L_turf) <= VAZZ_COMBAT_RADIUS

/// Starts the final attack if it is owed and this is a valid encounter. Returns TRUE if it started.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_try_start(atom/aim_target)
	vazz_duo_check_threshold()
	if(!final_available || !final_pending || final_active || leaping || world.time < final_retry_at || vazz_on_station())
		return FALSE
	var/mob/living/opponent = vazz_duo_player_of(aim_target)
	if(!vazz_duo_valid_opponent(opponent))
		opponent = null
		for(var/mob/living/candidate as anything in vazz_combat_candidates())
			if(vazz_duo_valid_opponent(candidate))
				opponent = candidate
				break
	if(!opponent)
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(vazz_duo_summon), opponent)
	return TRUE

/**
 * The transition into the final phase: a warning during which Vazz rises above a blood circle, and the companion rising near the opponent.
 * Vazz stays on his current turf throughout the summon; he floats above a blood circle (see vazz_summon_animation_start) until the final phase ends.
 *
 * final_active is set before the first sleep, so a second summon cannot start. Every step after a sleep checks
 * final_serial, which vazz_duo_cleanup() advances.
 *
 * Arguments:
 * * opponent - The player the final phase is fought against.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_summon(mob/living/opponent)
	final_active = TRUE
	var/serial = ++final_serial
	final_participants = list()
	final_phase_escapees = list()
	final_participant_defeated = list()
	final_out_of_reach_since = list()
	final_companion_awake = FALSE
	final_next_vazz_attack_at = 0
	final_step = 1

	// Snapshot everyone already taking part in this fight. A later escape by one player must not end a duo fight
	// while another participant is still present.
	var/list/participants = vazz_combat_candidates()
	if(opponent && !(opponent in participants))
		participants += opponent
	for(var/mob/living/participant as anything in participants)
		if(!vazz_duo_valid_opponent(participant))
			continue
		var/participant_uid = participant.UID()
		final_participants[participant_uid] = WEAKREF(participant)
		RegisterSignal(participant, COMSIG_MOVABLE_TELEPORTING, PROC_REF(vazz_duo_on_opponent_teleport))
		RegisterSignal(participant, COMSIG_LIVING_DEATH, PROC_REF(vazz_duo_on_opponent_death))
	if(!length(final_participants))
		final_active = FALSE
		final_serial++
		return

	// Nothing from the regular kit may run alongside the final phase.
	vazz_clear_arena()
	vazz_shield_off()
	vazz_leap_abort()
	vazz_clear_hounds()
	vazz_clear_marks()
	// Vazz stays on this turf during the summon and the final phase; only the separate post-victory sequence relocates him.
	if(!client)
		vazz_lose_target()
	walk(src, 0)
	GLOB.move_manager.stop_looping(src)
	vazz_lock_state(VAZZ_DUO_WARNING + VAZZ_DUO_SUMMON_TIME + VAZZ_DUO_RISE_TIME + VAZZ_DUO_POSE_HOLD)
	swat_suppressed_until = busy_until
	addtimer(CALLBACK(src, PROC_REF(vazz_duo_tick), serial), VAZZ_DUO_TICK)

	var/turf/opponent_turf = get_turf(opponent)
	var/turf/summon_turf = vazz_pick_turf_around(opponent_turf, VAZZ_DUO_SUMMON_MIN_DISTANCE, VAZZ_DUO_SUMMON_MAX_DISTANCE, TRUE) || vazz_leap_landing_turf(opponent_turf) || get_turf(src)
	face_atom(opponent)
	vazz_summon_animation_start() // the circle forms and Vazz rises while the warning lasts; vazz_duo_cleanup() brings him down
	visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] припадает к земле. Кровь вокруг начинает кипеть!"))
	if(final_escapees[opponent.UID()])
		to_chat(opponent, span_colossus("<b>Ты думал, сбежав от нас, ты действительно не будешь сражаться с моим другом? Как наивно...</b>"))
	else
		to_chat(opponent, span_colossus("<b>[pick("Он долго ждал достойного противника. Покажи, что не зря привлёк его внимание.")]</b>"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	vazz_blood_spike_ring()
	SLEEP_CHECK_DEATH(src, VAZZ_DUO_WARNING)
	if(serial != final_serial)
		return

	leap_effects = list(new /obj/effect/temp_visual/dragon_swoop/vazz_landing(summon_turf, VAZZ_DUO_SUMMON_TIME))
	// Blood wells up where the companion will rise: the omen, and the first pools for its blood attacks.
	for(var/turf/pool_turf in RANGE_TURFS(1, summon_turf))
		if(!pool_turf.density)
			new /obj/effect/decal/cleanable/blood/bubblegum(pool_turf)
	vazz_blood_spike_ring(summon_turf)
	SLEEP_CHECK_DEATH(src, VAZZ_DUO_SUMMON_TIME)
	if(serial != final_serial)
		return

	var/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/companion = new(summon_turf, src)
	if(QDELETED(companion))
		vazz_duo_interrupt()
		return
	final_companion = companion
	companion.shadow_rise(VAZZ_DUO_RISE_TIME)
	for(var/mob/living/player as anything in vazz_clients_near(summon_turf, VAZZ_COMBAT_RADIUS))
		shake_camera(player, 4, 3)
		to_chat(player, span_userdanger("Из лужи крови поднимается тень Бубльгума!"))
	SLEEP_CHECK_DEATH(src, VAZZ_DUO_RISE_TIME)
	if(serial != final_serial)
		return
	var/list/active_participants = vazz_duo_active_participants()
	if(!length(active_participants))
		return // The tick handles a full retreat and its healing.
	var/mob/living/first_target = vazz_duo_pick_shadow_target(active_participants)
	companion.shadow_wake(first_target || opponent)
	final_companion_awake = TRUE
	SLEEP_CHECK_DEATH(src, VAZZ_DUO_POSE_HOLD)
	if(serial != final_serial)
		return
	// The flight continues for as long as the shadow lives. vazz_duo_tick() detects its death and routes through
	// vazz_duo_companion_lost() -> vazz_duo_cleanup(), which brings Vazz down at the moment his invulnerability ends.
	final_next_vazz_attack_at = world.time + VAZZ_DUO_VAZZ_ATTACK_GAP

/// After victory, Vazz reappears near the battle area. This landing does not harm anyone.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_land(turf/near)
	if(near && near.z == z)
		var/turf/landing = vazz_pick_turf_around(near, VAZZ_DUO_SUMMON_MIN_DISTANCE, VAZZ_DUO_SUMMON_MAX_DISTANCE, TRUE) || vazz_leap_landing_turf(near)
		landing = vazz_safe_landing(landing)
		if(landing)
			forceMove(landing)
	vazz_leap_abort() // Visible and solid again; final_active still protects Vazz from damage and movement.
	walk(src, 0)
	GLOB.move_manager.stop_looping(src)
	vazz_tremor()

/// Returns the participants who are still actively fighting; escaped and defeated players are removed from the roster.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_active_participants()
	var/list/active = list()
	for(var/participant_uid in final_participants)
		if(final_participant_defeated[participant_uid])
			continue // Death signal may arrive just before the mob is deleted.
		var/datum/weakref/participant_ref = final_participants[participant_uid]
		var/mob/living/participant = participant_ref?.resolve()
		if(!participant)
			final_phase_escapees[participant_uid] = TRUE
			final_escapees[participant_uid] = TRUE
			continue
		if(participant.stat == DEAD || participant.InCritical())
			final_participant_defeated[participant_uid] = TRUE
			continue
		if(final_phase_escapees[participant_uid])
			continue
		if(vazz_duo_opponent_escaped(participant))
			final_phase_escapees[participant_uid] = TRUE
			final_escapees[participant_uid] = TRUE
			continue
		active += participant
	return active

/// Picks the shadow's target independently from Vazz's support target selection.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_pick_shadow_target(list/participants)
	var/mob/living/best
	var/best_time = INFINITY
	var/best_dist = INFINITY
	for(var/mob/living/participant as anything in participants)
		var/last_time = last_targeted[participant.UID()] || 0
		var/dist = final_companion ? get_dist(final_companion, participant) : get_dist(src, participant)
		if(last_time < best_time || (last_time == best_time && dist < best_dist))
			best = participant
			best_time = last_time
			best_dist = dist
	return best

/// Keeps Vazz close enough to support Shadow Bubblegum when the companion chases a distant participant.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_follow_shadow(mob/living/shadow_target)
	if(!final_active || !final_companion || !final_companion_awake || client || leaping || world.time < busy_until)
		return FALSE
	var/turf/here = get_turf(src)
	var/turf/companion_turf = get_turf(final_companion)
	if(!here || !companion_turf || companion_turf.z != here.z)
		return FALSE
	var/turf/anchor_turf = companion_turf
	// If Bubblegum's current opponent has already moved outside Vazz's support radius, appear near the fight itself.
	if(shadow_target)
		var/turf/target_turf = get_turf(shadow_target)
		if(target_turf && target_turf.z == here.z && get_dist(here, target_turf) > VAZZ_COMBAT_RADIUS)
			anchor_turf = target_turf
	if(get_dist(here, anchor_turf) <= VAZZ_DUO_FOLLOW_DISTANCE)
		return FALSE
	var/turf/landing = vazz_pick_turf_around(anchor_turf, VAZZ_DUO_SUMMON_MIN_DISTANCE, VAZZ_DUO_SUMMON_MAX_DISTANCE, TRUE)
	if(!landing)
		return FALSE
	walk(src, 0)
	GLOB.move_manager.stop_looping(src)
	if(!vazz_blink(landing))
		return FALSE
	nav_path = null
	nav_goal = null
	patrol_destination = null
	patrol_last_pos = null
	return TRUE

/// Watches every participant instead of tying the encounter to the first target. One escape does not cancel a fight while another player remains.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_tick(serial)
	if(QDELETED(src) || stat == DEAD || serial != final_serial)
		return
	// Once the companion has risen, a dead or deleted one was destroyed by somebody else.
	if(final_companion && (QDELETED(final_companion) || final_companion.stat == DEAD))
		vazz_duo_companion_lost()
		return
	if(vazz_on_station() || (final_companion && is_station_level(final_companion.z)))
		vazz_duo_interrupt()
		return

	var/list/active_participants = vazz_duo_active_participants()
	if(!length(active_participants))
		if(length(final_participant_defeated))
			if(!final_companion)
				vazz_duo_interrupt() // Nobody can win the duo before the companion has actually appeared.
				return
			var/mob/living/last_victim
			for(var/participant_uid in final_participant_defeated)
				var/datum/weakref/victim_ref = final_participants[participant_uid]
				last_victim = victim_ref?.resolve()
				if(last_victim)
					break
			vazz_duo_victory(last_victim)
		else
			vazz_duo_reset_after_escape()
		return

	vazz_duo_coordinate(active_participants)
	addtimer(CALLBACK(src, PROC_REF(vazz_duo_tick), serial), VAZZ_DUO_TICK)

/// Whether one participant got away. A jaunter or another Z level counts at once; ordinary distance gets a grace period.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_opponent_escaped(mob/living/opponent)
	if(!opponent || QDELETED(opponent))
		return TRUE
	var/participant_uid = opponent.UID()
	var/turf/opponent_turf = get_turf(opponent)
	if(!opponent.client || !opponent_turf || opponent_turf.z != z || final_phase_escapees[participant_uid])
		return TRUE
	var/in_reach = get_dist(src, opponent_turf) <= VAZZ_DUO_ESCAPE_DISTANCE || (final_companion && get_dist(final_companion, opponent_turf) <= VAZZ_DUO_ESCAPE_DISTANCE)
	if(in_reach && vazz_can_harm(opponent))
		final_out_of_reach_since[participant_uid] = 0
		return FALSE
	var/out_since = final_out_of_reach_since[participant_uid] || 0
	if(!out_since)
		final_out_of_reach_since[participant_uid] = world.time
		return FALSE
	return world.time >= out_since + VAZZ_DUO_ESCAPE_GRACE

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_on_opponent_teleport(mob/living/source, turf/origin, turf/destination)
	SIGNAL_HANDLER
	// Only a jaunter tunnel is an immediate escape; other movement gets the regular distance grace period.
	if(locate(/obj/effect/portal/jaunt_tunnel) in range(1, origin))
		var/participant_uid = source.UID()
		final_phase_escapees[participant_uid] = TRUE
		final_escapees[participant_uid] = TRUE

/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_on_opponent_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	final_participant_defeated[source.UID()] = TRUE

/**
 * Coordinates two independent attackers: Bubblegum follows its own attack cooldown, while Vazz repositions near it when needed and uses slower support attacks.
 *
 * Arguments:
 * * participants - The players still taking part in the final encounter.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_coordinate(list/participants)
	if(!final_companion || !final_companion_awake || leaping || !length(participants))
		return
	if(final_companion.enraged != enraged)
		final_companion.shadow_set_difficulty(enraged)
	var/mob/living/shadow_target = vazz_duo_player_of(final_companion.target)
	if(!shadow_target || !(shadow_target in participants))
		shadow_target = vazz_duo_pick_shadow_target(participants)
		if(shadow_target)
			final_companion.GiveTarget(shadow_target)
	if(!client && world.time >= busy_until)
		vazz_duo_follow_shadow(shadow_target)
	// Mark the shadow's current opponent as recently targeted so Vazz prefers the other participant whenever possible.
	if(shadow_target)
		last_targeted[shadow_target.UID()] = world.time
	// Bubblegum owns its attack cycle. OpenFire() is intentionally passive for a summoned shadow,
	// so ask it to start its next normal Bubblegum attack only when its own cooldown/recovery allow it.
	if(!final_companion.client && !final_companion.shadow_is_attacking() && world.time >= final_companion.ranged_cooldown && final_companion.recovery_time < world.time)
		INVOKE_ASYNC(final_companion, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow, shadow_attack))
	// Vazz supports from his current position on an independent, slower rotation. Bubblegum never waits for him.
	if(client || world.time < busy_until || world.time < final_next_vazz_attack_at)
		return
	if(vazz_duo_vazz_turn(participants, shadow_target))
		final_next_vazz_attack_at = world.time + vazz_time(VAZZ_DUO_VAZZ_ATTACK_GAP)

/// Vazz's support turn: stationary attacks only. When two players remain, avoid the one currently targeted by Bubblegum.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_vazz_turn(list/participants, mob/living/shadow_target)
	var/static/list/duo_sequence = list(VAZZ_ATTACK_BLASTERS, VAZZ_ATTACK_HOUNDS, VAZZ_ATTACK_CROSS)
	var/list/candidates = list()
	for(var/mob/living/participant as anything in participants)
		if(vazz_valid_combat_target(participant))
			candidates += participant
	if(!length(candidates))
		return FALSE
	var/list/other_candidates = candidates.Copy()
	if(length(other_candidates) > 1 && (shadow_target in other_candidates))
		other_candidates -= shadow_target
	var/list/selection_pool = length(other_candidates) ? other_candidates : candidates
	var/mob/living/selected
	var/best_time = INFINITY
	var/best_dist = INFINITY
	for(var/mob/living/participant as anything in selection_pool)
		var/last_time = last_targeted[participant.UID()] || 0
		var/dist = get_dist(src, participant)
		if(last_time < best_time || (last_time == best_time && dist < best_dist))
			selected = participant
			best_time = last_time
			best_dist = dist
	if(!selected)
		return FALSE
	last_targeted[selected.UID()] = world.time
	var/atom/aim_target = (ismecha(selected.loc) || isspacepod(selected.loc)) ? selected.loc : selected
	var/turf/aim_turf = get_turf(aim_target)
	if(!aim_turf || aim_turf.z != z || !vazz_target_ok(aim_target))
		return FALSE
	var/attack_type = duo_sequence[final_step]
	final_step = (final_step % length(duo_sequence)) + 1
	if(attack_type == VAZZ_ATTACK_HOUNDS && (length(active_hounds) || ismecha(aim_target) || isspacepod(aim_target)))
		attack_type = VAZZ_ATTACK_BLASTERS
	melee_streak = 0
	vazz_announce_target(aim_target)
	switch(attack_type)
		if(VAZZ_ATTACK_BLASTERS)
			INVOKE_ASYNC(src, PROC_REF(vazz_blasters_attack), aim_target)
		if(VAZZ_ATTACK_HOUNDS)
			INVOKE_ASYNC(src, PROC_REF(vazz_hounds_attack), aim_target)
		if(VAZZ_ATTACK_CROSS)
			INVOKE_ASYNC(src, PROC_REF(vazz_cross_attack), aim_target)
	return TRUE

/// All participants escaped alive: end this attempt, heal 2000 HP and allow a later summon. A defeat prevents this reset.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_reset_after_escape()
	if(length(final_participant_defeated))
		return
	for(var/participant_uid in final_phase_escapees)
		final_escapees[participant_uid] = TRUE
	final_available = TRUE
	final_pending = TRUE
	final_retry_at = world.time + VAZZ_DUO_RETRY_DELAY
	var/heal = min(VAZZ_DUO_ESCAPE_HEAL, maxHealth - health)
	if(heal > 0)
		adjustHealth(-heal)
	vazz_duo_cleanup()
	vazz_lose_target()
	visible_message(span_warning("Тень растворяется в крови. Раны [declent_ru(GENITIVE)] затягиваются, но призыв ещё может повториться."))


/// The duo won: process every participant it actually defeated, but do not punish players who escaped.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_victory(mob/living/victim)
	var/turf/battle_turf = get_turf(victim) || get_turf(final_companion) || get_turf(src)
	var/list/defeated_victims = list()
	for(var/participant_uid in final_participant_defeated)
		var/datum/weakref/victim_ref = final_participants[participant_uid]
		var/mob/living/defeated_victim = victim_ref?.resolve()
		if(defeated_victim && !(defeated_victim in defeated_victims))
			defeated_victims += defeated_victim
	if(victim && !(victim in defeated_victims))
		defeated_victims += victim
	final_available = FALSE
	final_pending = FALSE
	vazz_duo_cleanup(TRUE) // an instant landing: Vazz hides for the leap that follows
	vazz_lose_target()
	visible_message(span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] вскидывает руку. Бой окончен, тень уходит в кровь."))
	for(var/mob/living/defeated_victim as anything in defeated_victims)
		if(QDELETED(defeated_victim))
			continue
		if(enraged)
			if(defeated_victim.stat != DEAD)
				defeated_victim.death()
		else
			vazz_duo_send_away(defeated_victim)
	var/heal = min(VAZZ_FINAL_VICTORY_HEAL, maxHealth - health)
	if(heal > 0)
		adjustHealth(-heal)
	vazz_lock_state(VAZZ_DUO_VICTORY_LOCK_TIME)
	INVOKE_ASYNC(src, PROC_REF(vazz_duo_victory_landing), battle_turf)

/// Normal mode: the defeated player is moved to a station beacon, like the bodies Vazz rescues (and, as there, not an Ash Walker).
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_send_away(mob/living/victim)
	if(!vazz_is_rescue_body_type(victim))
		return
	var/turf/destination = vazz_find_evac_turf()
	if(!destination)
		return
	if(ismecha(victim.loc))
		var/obj/mecha/mech = victim.loc
		mech.go_out(TRUE)
	else if(isspacepod(victim.loc))
		var/obj/spacepod/pod = victim.loc
		if(pod.pilot == victim)
			pod.eject_pilot()
		else
			pod.eject_passenger(victim)
	victim.buckled?.unbuckle_mob(victim, TRUE)
	new /obj/effect/temp_visual/vazz_evac(get_turf(victim))
	victim.forceMove(destination)
	new /obj/effect/temp_visual/vazz_evac(destination)
	playsound(destination, 'sound/weapons/resonator_blast.ogg', 50, TRUE)
	to_chat(victim, span_userdanger("Вазз вышвыривает вас с поля боя."))

/// Vazz leaves and returns near the defeated participants, without dealing damage.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_victory_landing(turf/battle_turf)
	var/token = ++leap_token
	vazz_leap_hide(VAZZ_LEAP_TAKEOFF_TIME)
	playsound(src, 'sound/effects/bamf.ogg', 100, TRUE)
	SLEEP_CHECK_DEATH(src, VAZZ_LEAP_TAKEOFF_TIME)
	if(token != leap_token)
		return
	vazz_duo_land(battle_turf)

/// The companion was destroyed: the final attack is spent and Vazz gets nothing for it.
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_companion_lost()
	var/list/active_participants = vazz_duo_active_participants()
	final_available = FALSE
	final_pending = FALSE
	vazz_duo_cleanup()
	if(length(active_participants))
		GiveTarget(active_participants[1])
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] на миг замирает, глядя на то, что осталось от его друга."))

/**
 * The final phase was interrupted for a reason other than the whole team escaping: everything temporary is removed and the attack stays owed.
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_interrupt()
	final_retry_at = world.time + VAZZ_DUO_RETRY_DELAY
	vazz_duo_cleanup()
	vazz_lose_target()
	visible_message(span_warning("Тень рядом с [declent_ru(INSTRUMENTAL)] растворяется в крови. Это ещё не конец."))

/**
 * Ends the running final phase and removes everything temporary: the companion, skulls, projectiles and hounds.
 *
 * Safe to call at any time, including on death and deletion. It does not spend the attack. It also ends the flight.
 *
 * Arguments:
 * * instant_flight - Skip the smooth descent (death, deletion, or a leap that hides Vazz right after).
 */
/mob/living/simple_animal/hostile/megafauna/vazz/proc/vazz_duo_cleanup(instant_flight = FALSE)
	if(!final_active)
		return
	final_active = FALSE
	final_serial++ // Stops the tick, the summoning and any of Vazz's attacks still winding up.
	for(var/participant_uid in final_participants)
		var/datum/weakref/participant_ref = final_participants[participant_uid]
		var/mob/living/participant = participant_ref?.resolve()
		if(participant)
			UnregisterSignal(participant, list(COMSIG_MOVABLE_TELEPORTING, COMSIG_LIVING_DEATH))
	final_participants.Cut()
	final_phase_escapees.Cut()
	final_participant_defeated.Cut()
	final_out_of_reach_since.Cut()
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/companion = final_companion
	final_companion = null
	final_companion_awake = FALSE
	if(!QDELETED(companion))
		companion.shadow_dismiss()
	for(var/datum/weakref/effect_ref in final_effects)
		var/datum/effect = effect_ref.resolve()
		if(effect)
			qdel(effect)
	final_effects.Cut()
	vazz_clear_hounds()
	vazz_clear_marks()
	vazz_leap_abort()
	vazz_pose_clear()
	if(world.time < busy_until)
		vazz_lock_state(1 SECONDS, 1 SECONDS)
	vazz_summon_animation_end(instant_flight) // after the lock above, which it may extend for the descent

#undef VAZZ_FINAL_HEALTH_FRACTION
#undef VAZZ_FINAL_VICTORY_HEAL
#undef VAZZ_DUO_ESCAPE_HEAL
#undef VAZZ_DUO_WARNING
#undef VAZZ_DUO_SUMMON_TIME
#undef VAZZ_DUO_RISE_TIME
#undef VAZZ_DUO_POSE_HOLD
#undef VAZZ_DUO_VICTORY_LOCK_TIME
#undef VAZZ_DUO_VAZZ_ATTACK_GAP
#undef VAZZ_DUO_FOLLOW_DISTANCE
#undef VAZZ_DUO_SUMMON_MIN_DISTANCE
#undef VAZZ_DUO_SUMMON_MAX_DISTANCE
#undef VAZZ_DUO_TICK
#undef VAZZ_DUO_ESCAPE_DISTANCE
#undef VAZZ_DUO_ESCAPE_GRACE
#undef VAZZ_DUO_RETRY_DELAY
#undef VAZZ_ATTACK_BLOOD_LEAP
#undef VAZZ_BOLT_MIN_FLIGHT
#undef VAZZ_BOLT_SPOT_CANDIDATES
#undef VAZZ_FLIGHT_STATE
#undef VAZZ_FLIGHT_HEIGHT
#undef VAZZ_FLIGHT_STEP_TIME
#undef VAZZ_FLIGHT_BOB
#undef VAZZ_FLIGHT_SWAY
#undef VAZZ_FLIGHT_CIRCLE_TURN_TIME
#undef VAZZ_FLIGHT_CIRCLE_ALPHA
#undef VAZZ_FLIGHT_DESCENT_TIME
#undef VAZZ_LEAP_COOLDOWN
#undef VAZZ_LEAP_CHANCE
#undef VAZZ_LEAP_MIN_DISTANCE
#undef VAZZ_LEAP_MAX_DISTANCE
#undef VAZZ_LEAP_WARNING
#undef VAZZ_LEAP_ORB_TRAVEL
#undef VAZZ_LEAP_WEB_WINDUP
#undef VAZZ_LEAP_ORB_RADIUS
#undef VAZZ_LEAP_WEB_DAMAGE
#undef VAZZ_LEAP_WEB_COLOR
#undef VAZZ_LEAP_TAKEOFF_TIME
#undef VAZZ_LEAP_RECOVERY
#undef VAZZ_LEAP_CORE_RADIUS
#undef VAZZ_LEAP_CORE_DAMAGE
#undef VAZZ_LEAP_THROW_RANGE
#undef VAZZ_LEAP_TRAIT
#undef VAZZ_SUMMON_TRAIT
#undef VAZZ_ATTACK_CHARGE
#undef VAZZ_ATTACK_CROSS
#undef VAZZ_ATTACK_SHOT
#undef VAZZ_ATTACK_BLASTERS
#undef VAZZ_ATTACK_ARENA
#undef VAZZ_MELEE_STREAK_LIMIT
#undef VAZZ_MELEE_WINDOW
#undef VAZZ_MELEE_WINDOW_DISTANCE
#undef VAZZ_CROSS_ARM_LENGTH
#undef VAZZ_CROSS_WINDUP
#undef VAZZ_FOLLOWUP_WINDUP
#undef VAZZ_CROSS_RECOVERY
#undef VAZZ_CROSS_DAMAGE
#undef VAZZ_CHARGE_LENGTH
#undef VAZZ_CHARGE_WINDUP
#undef VAZZ_CHARGE_FOLLOWUP_WINDUP
#undef VAZZ_CHARGE_STEP_TIME
#undef VAZZ_CHARGE_RECOVERY
#undef VAZZ_CHARGE_COOLDOWN
#undef VAZZ_CHARGE_FAR_DISTANCE
#undef VAZZ_CHARGE_DAMAGE
#undef VAZZ_CHARGE_THROW_RANGE
#undef VAZZ_SHOT_RANGE
#undef VAZZ_SHOT_WINDUP
#undef VAZZ_SHOT_RECOVERY
#undef VAZZ_SHOT_BLINK_MIN_DISTANCE
#undef VAZZ_SHOT_BLINK_MAX_DISTANCE
#undef VAZZ_BLASTER_COUNT
#undef VAZZ_BLASTER_RANGE
#undef VAZZ_BLASTER_MIN_DISTANCE
#undef VAZZ_BLASTER_MAX_DISTANCE
#undef VAZZ_BLASTER_WINDUP
#undef VAZZ_BLASTER_STAGGER
#undef VAZZ_BLASTER_RECOVERY
#undef VAZZ_BLASTER_DAMAGE
#undef VAZZ_SKULL_LEAVE_TIME
#undef VAZZ_SKULL_SCALE
#undef VAZZ_ARENA_RADIUS
#undef VAZZ_ARENA_WAVES_NORMAL
#undef VAZZ_ARENA_WAVES_ENRAGED
#undef VAZZ_ARENA_DOWNTIME
#undef VAZZ_ARENA_ESCAPE_TICK
#undef VAZZ_ARENA_ESCAPE_DELAY
#undef VAZZ_ARENA_ESCAPE_HEAL_FRACTION
#undef VAZZ_ARENA_ESCAPE_LANES
#undef VAZZ_ARENA_ESCAPE_FAN_SKULLS
#undef VAZZ_ESCAPE_LIGHT_RANGE
#undef VAZZ_ARENA_SETUP
#undef VAZZ_ARENA_WAVE_PERIOD
#undef VAZZ_ARENA_RECOVERY
#undef VAZZ_ARENA_BLASTERS
#undef VAZZ_ARENA_BLASTER_WINDUP
#undef VAZZ_ARENA_BLASTER_DAMAGE
#undef VAZZ_ARENA_BOLT_SKULLS
#undef VAZZ_ARENA_BOLT_CHARGE
#undef VAZZ_BOLT_DAMAGE
#undef VAZZ_ARENA_BARRAGE_CHARGE
#undef VAZZ_ARENA_BARRAGE_BURST
#undef VAZZ_ARENA_BARRAGE_DELAY
#undef VAZZ_ARENA_BARRAGE_RANGE
#undef VAZZ_ARENA_SAFE_WIDTH
#undef VAZZ_ARENA_SAFE_WIDTH_ENRAGED
#undef VAZZ_ARENA_WALL_DURATION
#undef VAZZ_FIRE_TIME
#undef VAZZ_ANCHOR_LIFETIME
#undef VAZZ_HOUND_COLOR
#undef VAZZ_HOUND_LIGHT_RANGE
#undef VAZZ_HOUND_LIGHT_POWER
#undef VAZZ_BOLT_PATH_WIDTH
#undef VAZZ_BOLT_PATH_CORE_WIDTH
#undef VAZZ_BOLT_PATH_COLOR
#undef VAZZ_BOLT_PATH_CORE_COLOR
#undef VAZZ_SWAT_DAMAGE
#undef VAZZ_SWAT_INTERVAL
#undef VAZZ_SWAT_DURING_RECOVERY
#undef VAZZ_CHARGE_PUNISH_WINDOW
#undef VAZZ_CHARGE_TELEGRAPH_SCALE
#undef VAZZ_SPIKE_RING_RADIUS
#undef VAZZ_SPIKE_RING_COUNT
#undef VAZZ_SPIKE_RING_STEP
#undef VAZZ_SPIKE_RING_PULSE
#undef VAZZ_BLOOD_COLOR
#undef VAZZ_BLASTER_LANE_SPACING
#undef VAZZ_BLASTER_LANE_AIM
#undef VAZZ_PATROL_TICK
#undef VAZZ_COMBAT_REACQUIRE_GRACE
#undef VAZZ_PATROL_PAUSE_MIN
#undef VAZZ_PATROL_PAUSE_MAX
#undef VAZZ_PATROL_STUCK_LIMIT
#undef VAZZ_PATROL_ARRIVE_DISTANCE
#undef VAZZ_PATROL_HUNT_CHANCE
#undef VAZZ_PATROL_HUNT_RANGE
#undef VAZZ_TREMOR_RANGE
#undef VAZZ_TREMOR_CAMERA_RANGE
#undef VAZZ_TASK_FEED
#undef VAZZ_TASK_SCAN_INTERVAL
#undef VAZZ_TASK_SCAN_RANGE
#undef VAZZ_TASK_TIMEOUT
#undef VAZZ_CRUSHER_WINDUP
#undef VAZZ_CRUSHER_ROCK_ATTEMPTS
#undef VAZZ_FEED_HEALTH_THRESHOLD
#undef VAZZ_FEED_HEAL_FRACTION
#undef VAZZ_FEED_TOTAL_CAP_FRACTION
#undef VAZZ_FEED_TIME
#undef VAZZ_FEED_COOLDOWN
#undef VAZZ_FEED_TENDRIL_EXCLUSION_RADIUS
#undef VAZZ_FEED_SITE_GRID
#undef VAZZ_FEED_SITE_COOLDOWN
#undef VAZZ_PHASE2_MELEE_WINDOW
#undef VAZZ_PHASE2_CHARGE_FAR_DISTANCE
#undef VAZZ_PHASE2_CHARGE_COOLDOWN
#undef VAZZ_PHASE2_SHOT_BLINK_MIN_DISTANCE
#undef VAZZ_PHASE2_SHOT_BLINK_MAX_DISTANCE
#undef VAZZ_POSE_SHOT_HOP
#undef VAZZ_POSE_SHOT_FIRE
#undef VAZZ_ATTACK_CRUSHER
#undef VAZZ_CRUSHER_SHOT_COOLDOWN
#undef VAZZ_CRUSHER_RESULT_TIMEOUT
#undef VAZZ_CRUSHER_MARKED_DAMAGE
#undef VAZZ_POSE_CRUSHER
#undef VAZZ_CHARGE_SERIES
#undef VAZZ_CHARGE_SERIES_WOUNDED
#undef VAZZ_CHARGE_SERIES_ENRAGED
#undef VAZZ_CHARGE_SERIES_ENRAGED_WOUNDED
#undef VAZZ_THUNDER_DELAY
#undef VAZZ_THUNDER_DAMAGE
#undef VAZZ_THUNDER_COUNT
#undef VAZZ_THUNDER_COUNT_ENRAGED
#undef VAZZ_THUNDER_EXTRA_COUNT
#undef VAZZ_THUNDER_EXTRA_COUNT_ENRAGED
#undef VAZZ_DEATH_WATCH_TICK
#undef VAZZ_DEATH_WATCH_IDLE_TICK
#undef VAZZ_EVAC_DELAY
#undef VAZZ_EVAC_BEACON_RADIUS
#undef VAZZ_COMBAT_RADIUS
#undef VAZZ_MARK_DURATION
#undef VAZZ_MARK_MESSAGE_COOLDOWN
#undef VAZZ_CANCEL_RECOVERY
#undef VAZZ_ATTACKER_MEMORY
#undef VAZZ_NAV_MAX_NODES
#undef VAZZ_ESCAPE_NODES_PER_TICK
#undef VAZZ_ESCAPE_TICK
#undef VAZZ_PLAN_FOUND
#undef VAZZ_PLAN_LIMIT
#undef VAZZ_PLAN_NO_ROUTE
#undef VAZZ_PLAN_DIG_LIMIT
#undef VAZZ_PLAN_DEFERRED
#undef VAZZ_NAV_TICK_BUDGET
#undef VAZZ_NAV_SEARCH_MAX_NODES
#undef VAZZ_NAV_SEARCH_LIFETIME
#undef VAZZ_NAV_RESUME_DELAY
#undef VAZZ_NAV_ISOLATED_CONFIRM
#undef VAZZ_NAV_ISOLATED_WAIT
#undef VAZZ_NAV_FALLBACK_COOLDOWN
#undef VAZZ_ESCAPE_ABANDON_WAIT
#undef VAZZ_ESCAPE_RETRY_DELAY
#undef VAZZ_ESCAPE_SESSION_TIMEOUT
#undef VAZZ_ESCAPE_MAX_DIGS
#undef VAZZ_ESCAPE_NO_ROUTE_LIMIT
#undef VAZZ_ESCAPE_GOAL_TIMEOUT
#undef VAZZ_NAV_FALLBACK_DELAY
#undef VAZZ_NAV_FALLBACK_TIMEOUT
#undef VAZZ_NAV_FALLBACK_MAX_DIGS
#undef VAZZ_NAV_STEP_COST
#undef VAZZ_NAV_DIG_COST
#undef VAZZ_SAFE_BLINK_RADIUS
#undef VAZZ_LAVA_RECOVERY_RADIUS
#undef VAZZ_LAVA_RECOVERY_RETRY
#undef VAZZ_NAV_LOOKAHEAD
#undef VAZZ_NAV_REPLAN_TIME
#undef VAZZ_NAV_STUCK_EVENTS
#undef VAZZ_NAV_BLOCK_TIME
#undef VAZZ_NAV_BAD_GOAL_TIME
#undef VAZZ_NAV_GOAL_TIMEOUT
#undef VAZZ_NAV_MAX_DIGS_EXPLORE
#undef VAZZ_NAV_MAX_DIGS_RESCUE
#undef VAZZ_EXPLORE_FAIL_LIMIT
#undef VAZZ_EXPLORE_CELL
#undef VAZZ_EXPLORE_RADIUS
#undef VAZZ_EXPLORE_MIN_DISTANCE
#undef VAZZ_EXPLORE_CANDIDATES
#undef VAZZ_EXPLORE_PLAN_ATTEMPTS
#undef VAZZ_EXPLORE_RECENT
#undef VAZZ_STATION_WANDER_RADIUS
#undef VAZZ_TASK_IDLE
#undef VAZZ_TASK_RESCUE
#undef VAZZ_RESCUE_DISTANCE
#undef VAZZ_RESCUE_TIMEOUT
#undef VAZZ_RESCUE_RETRY_DELAY
#undef VAZZ_ATTACK_HOUNDS
#undef VAZZ_HOUNDS_COUNT
#undef VAZZ_HOUNDS_COUNT_ENRAGED
#undef VAZZ_HOUNDS_WINDUP
#undef VAZZ_HOUNDS_STAGGER
#undef VAZZ_HOUNDS_RECOVERY
#undef VAZZ_HOUND_DAMAGE
#undef VAZZ_HOUND_EMERGE_TIME
#undef VAZZ_HOUND_SPAWN_DISTANCE
#undef VAZZ_HOUND_SPAWN_SIDE
#undef VAZZ_HOUND_PAIR_SPACING
#undef VAZZ_HOUND_MIN_SPAWN_DISTANCE
#undef VAZZ_HOUND_STEP_TIME
#undef VAZZ_HOUND_MIN_STEP_TIME
#undef VAZZ_HOUND_MAX_STEPS
#undef VAZZ_HOUND_MAX_RANGE
#undef VAZZ_HOUND_RECALC_STEPS
#undef VAZZ_HOUND_TURN_RATE
#undef VAZZ_HOUND_WIND_AMPLITUDE
#undef VAZZ_HOUND_WIND_SPEED
#undef VAZZ_HOUND_STALL_STEPS
#undef VAZZ_HOUND_FOCUS_STEPS
#undef VAZZ_HOUND_MAX_STALLS
#undef VAZZ_HOUND_MAX_BLOCKED
#undef VAZZ_HOUND_LUNGE_TIME
#undef VAZZ_HOUND_MAX_LUNGES
#undef VAZZ_HOUND_TAIL_TIME
#undef VAZZ_HOUND_DURATION
