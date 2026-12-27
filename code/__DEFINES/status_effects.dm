
//These are all the different status effects. Use the paths for each effect in the defines.

///if it allows multiple instances of the effect
#define STATUS_EFFECT_MULTIPLE 0
///if it allows only one, preventing new instances
#define STATUS_EFFECT_UNIQUE 1
///if it allows only one, but new instances replace
#define STATUS_EFFECT_REPLACE 2
/// if it only allows one, and new instances just instead refresh the timer
#define STATUS_EFFECT_REFRESH 3

/// Use in status effect "duration" to make it last forever
#define STATUS_EFFECT_PERMANENT -1
/// Use in status effect "tick_interval" to prevent it from calling tick()
#define STATUS_EFFECT_NO_TICK -1
/// Use in status effect "tick_interval" to guarantee that tick() gets called on every process()
#define STATUS_EFFECT_AUTO_TICK 0

///Processing flags - used to define the speed at which the status will work
///This is fast - 0.2s between ticks (I believe!)
#define STATUS_EFFECT_FAST_PROCESS 0
///This is slower and better for more intensive status effects - 1s between ticks
#define STATUS_EFFECT_NORMAL_PROCESS 1

#define STATUS_EFFECT_NECROPOLIS_CURSE /datum/status_effect/necropolis_curse
//several flags for the Necropolis curse status effect
///makes the edges of the target's screen obscured
#define CURSE_BLINDING (1<<0)
///causes gradual damage
#define CURSE_WASTING (1<<1)
///hands reach out from the sides of the screen, doing damage and stunning if they hit the target
#define CURSE_GRASPING (1<<2)

///////////
// BUFFS //
///////////

#define STATUS_EFFECT_SHADOW_MEND /datum/status_effect/shadow_mend //Quick, powerful heal that deals damage afterwards. Heals 15 brute/burn every second for 3 seconds.
#define STATUS_EFFECT_VOID_PRICE /datum/status_effect/void_price //The price of healing yourself with void energy. Deals 3 brute damage every 3 seconds for 30 seconds.
#define STATUS_EFFECT_EXERCISED /datum/status_effect/exercised //Prevents heart disease
#define STATUS_EFFECT_SHADOW_EMPOWER /datum/status_effect/shadow_empower // used in shadowpeople species, grants stronger heal effect

#define STATUS_EFFECT_HIPPOCRATIC_OATH /datum/status_effect/hippocraticOath //Gives you an aura of healing as well as regrowing the Rod of Asclepius if lost

#define STATUS_EFFECT_REGENERATIVE_CORE /datum/status_effect/regenerative_core

#define STATUS_EFFECT_LAVALAND_NO_PAIN /datum/status_effect/lavaland_no_pain

#define STATUS_EFFECT_LAVALAND_ETERNAL_BLEEDING_FIX /datum/status_effect/lavaland_eternal_bleeding_fix

#define STATUS_EFFECT_LAVALAND_NIGHT_VISION /datum/status_effect/lavaland_night_vision

#define STATUS_EFFECT_LAVALAND_BLOOD_REGEN /datum/status_effect/lavaland_blood_regen

#define STATUS_EFFECT_DRASK_COMA /datum/status_effect/drask_coma

#define STATUS_EFFECT_TERROR_REGEN /datum/status_effect/terror/regeneration   //over time healing, 125 HP within 25~ seconds

#define STATUS_EFFECT_TERROR_FOOD_REGEN /datum/status_effect/terror/food_regen   //over time healing for mobs to gain full HP within 25~ seconds

#define STATUS_EFFECT_THRALL_NET /datum/status_effect/thrall_net

/// Healing effect upplied on gorillas from eating bananas.
#define STATUS_EFFECT_BANANA_POWER /datum/status_effect/banana_power

//#define STATUS_EFFECT_VANGUARD /datum/status_effect/vanguard_shield //Grants temporary stun absorption, but will stun the user based on how many stuns they absorbed.
//#define STATUS_EFFECT_INATHNEQS_ENDOWMENT /datum/status_effect/inathneqs_endowment //A 15-second invulnerability and stun absorption, granted by Inath-neq.
//#define STATUS_EFFECT_WRAITHSPECS /datum/status_effect/wraith_spectacles

//#define STATUS_EFFECT_POWERREGEN /datum/status_effect/cyborg_power_regen //Regenerates power on a given cyborg over time

#define STATUS_EFFECT_HISGRACE /datum/status_effect/his_grace //His Grace.

//#define STATUS_EFFECT_WISH_GRANTERS_GIFT /datum/status_effect/wish_granters_gift //If you're currently resurrecting with the Wish Granter

#define STATUS_EFFECT_BLOODDRUNK /datum/status_effect/blooddrunk //Stun immunity and greatly reduced damage taken

#define STATUS_EFFECT_HOPE /datum/status_effect/hope // Healing that scales when injured (but not in deep crit), and nice messages to keep the hope

#define STATUS_EFFECT_DRAGON_STRENGTH /datum/status_effect/dragon_strength //similar to hope, but less powerfull.

/// Rapid burn/brute/oxy/blood healing from the changeling ability
#define STATUS_EFFECT_FLESHMEND /datum/status_effect/fleshmend

/// Handles changeling epinephrine overdose ability effects.
#define STATUS_EFFECT_EPINEPHRINE /datum/status_effect/epinephrine

/// Handles changeling speed boost and chemical cost.
#define STATUS_EFFECT_SPEEDLEGS /datum/status_effect/speedlegs

/// Handles changeling chameleon skin ability effects.
#define STATUS_EFFECT_CHAMELEON /datum/status_effect/chameleon

/// Handles changeling anatomic panacea ability effects.
#define STATUS_EFFECT_PANACEA /datum/status_effect/panacea

/// Stun resistance and halved damage for gargantua vampires.
#define STATUS_EFFECT_BLOOD_SWELL /datum/status_effect/bloodswell

/// Speed boost for gargantua vampires.
#define STATUS_EFFECT_BLOOD_RUSH /datum/status_effect/blood_rush

/// Slight antistun and healing, along with visual effect. Works only in range of the vault, and for 30 seconds after it ends.

#define STATUS_EFFECT_DRILL_PAYBACK /datum/status_effect/drill_payback

/// Prevents you from automatically grabbing walls to stop moving in space.
#define STATUS_EFFECT_UNBALANCED /datum/status_effect/unbalanced

#define STATUS_EFFECT_MUTATION /datum/status_effect/mutation

/// Mindflayer buffs
#define STATUS_EFFECT_FLAYER_REJUV /datum/status_effect/flayer_rejuv
#define STATUS_EFFECT_QUICKSILVER_FORM /datum/status_effect/quicksilver_form
#define STATUS_EFFECT_OVERCLOCK /datum/status_effect/overclock
#define STATUS_EFFECT_TERMINATOR_FORM /datum/status_effect/terminator_form

/////////////
// DEBUFFS //
/////////////

//#define STATUS_EFFECT_BELLIGERENT /datum/status_effect/belligerent //forces the affected to walk, doing damage if they try to run

//#define STATUS_EFFECT_GEISTRACKER /datum/status_effect/geis_tracker //if you're using geis, this tracks that and keeps you from using scripture

//#define STATUS_EFFECT_MANIAMOTOR /datum/status_effect/maniamotor //disrupts, damages, and confuses the affected as long as they're in range of the motor
//#define MAX_MANIA_SEVERITY 100 //how high the mania severity can go
//#define MANIA_DAMAGE_TO_CONVERT 90 //how much damage is required before it'll convert affected targets

//#define STATUS_EFFECT_HISWRATH /datum/status_effect/his_wrath //His Wrath.

#define STATUS_EFFECT_SUMMONEDGHOST /datum/status_effect/cultghost //is a cult ghost: can see dead people, can't manifest more ghosts

#define STATUS_EFFECT_DELAYED /datum/status_effect/delayed //delayed status effect: gets /datum/callback to call on expire, signal if we want to prevent and duration

#define STATUS_EFFECT_CRUSHERMARK /datum/status_effect/crusher_mark //if struck with a proto-kinetic crusher, takes a ton of damage

#define STATUS_EFFECT_FANG_EXHAUSTION /datum/status_effect/fang_exhaust // called by poison fang (crusher trophy)

#define STATUS_EFFECT_SAWBLEED /datum/status_effect/saw_bleed //if the bleed builds up enough, takes a ton of damage

#define STATUS_EFFECT_BLOODLETTING /datum/status_effect/saw_bleed/bloodletting //nerfed version

#define STATUS_EFFECT_BLOODSHED /datum/status_effect/saw_bleed/bloodshed //hba version

#define STATUS_EFFECT_STAMINADOT /datum/status_effect/stamina_dot

#define STATUS_EFFECT_OXYDOT /datum/status_effect/oxy_dot

#define STATUS_EFFECT_BLUESPACESLOWDOWN /datum/status_effect/bluespace_slowdown //Halfs victims next move modifier

#define STATUS_EFFECT_TAMING /datum/status_effect/taming //tames the target after enough tame stacks

#define STATUS_EFFECT_PACIFIED /datum/status_effect/pacifism //forces the pacifism trait

#define STATUS_EFFECT_SHADOW_BOXING /datum/status_effect/shadow_boxing

#define STATUS_EFFECT_MARK_PREY /datum/status_effect/mark_prey

#define STATUS_EFFECT_BUBBLEGUM_CURSE /datum/status_effect/bubblegum_curse //Bleeding. Damage over time. Fog. And, of course, a suprise for people that try to run away.

#define STATUS_EFFECT_DASH /datum/status_effect/dash // Grants the ability to dash, expiring after a few seconds

#define STATUS_EFFECT_VOMIT /datum/status_effect/tox_vomit // When carbon got enough tox damage - he will vomit.

/// Makes the mob unable to adjust stamina (Duration is changeable on creation)
#define STATUS_EFFECT_STAMINAREGEN_BLOCK /datum/status_effect/staminaregen_block

/// Makes the mob unable to metabolize reagents (Duration is changeable on creation)
#define STATUS_EFFECT_METABOLIZE_BLOCK /datum/status_effect/metabolize_block

/// Whether a moth's wings are burnt
#define STATUS_EFFECT_BURNT_WINGS /datum/status_effect/burnt_wings

//human status effects
// incapacitating
#define STATUS_EFFECT_STUN /datum/status_effect/incapacitating/stun
#define STATUS_EFFECT_WEAKENED /datum/status_effect/incapacitating/weakened
#define STATUS_EFFECT_IMMOBILIZED /datum/status_effect/incapacitating/immobilized
#define STATUS_EFFECT_SLEEPING /datum/status_effect/incapacitating/sleeping
#define STATUS_EFFECT_SLOWED /datum/status_effect/incapacitating/slowed
#define STATUS_EFFECT_DIRECTIONAL_SLOW /datum/status_effect/incapacitating/directional_slow
#define STATUS_EFFECT_PARALYZED /datum/status_effect/incapacitating/paralyzed
#define STATUS_EFFECT_KNOCKDOWN /datum/status_effect/incapacitating/knockdown
#define STATUS_EFFECT_CAPITULATED /datum/status_effect/incapacitating/capitulated
#define STATUS_EFFECT_ARMBAR /datum/status_effect/judo_armbar

// transient
#define STATUS_EFFECT_CONFUSION /datum/status_effect/transient/confusion
#define STATUS_EFFECT_DISORIENTED /datum/status_effect/transient/disoriented
#define STATUS_EFFECT_DIZZINESS /datum/status_effect/transient/dizziness
#define STATUS_EFFECT_DROWSINESS /datum/status_effect/transient/drowsiness
#define STATUS_EFFECT_DRUNKENNESS /datum/status_effect/transient/drunkenness
#define STATUS_EFFECT_SILENCED /datum/status_effect/transient/silence
#define STATUS_EFFECT_ABSSILENCED /datum/status_effect/transient/silence/absolute
#define STATUS_EFFECT_JITTER /datum/status_effect/transient/jittery
#define STATUS_EFFECT_CULT_SLUR /datum/status_effect/transient/cult_slurring
#define STATUS_EFFECT_CLOCK_CULT_SLUR /datum/status_effect/transient/clock_cult_slurring
#define STATUS_EFFECT_STAMMER /datum/status_effect/transient/stammering
#define STATUS_EFFECT_SLURRING /datum/status_effect/transient/slurring
#define STATUS_EFFECT_LOSE_BREATH /datum/status_effect/transient/lose_breath
#define STATUS_EFFECT_HALLUCINATION /datum/status_effect/transient/hallucination
#define STATUS_EFFECT_BLURRY_EYES /datum/status_effect/transient/eye_blurry
#define STATUS_EFFECT_BLINDED /datum/status_effect/transient/blindness
#define STATUS_EFFECT_DRUGGED /datum/status_effect/transient/drugged
#define STATUS_EFFECT_DISGUST /datum/status_effect/transient/disgust
#define STATUS_EFFECT_DEAF /datum/status_effect/transient/deaf

/////////////
// NEUTRAL //
/////////////

#define STATUS_EFFECT_HIGHFIVE /datum/status_effect/high_five
#define STATUS_EFFECT_DAP /datum/status_effect/high_five/dap
#define STATUS_EFFECT_HANDSHAKE /datum/status_effect/high_five/handshake

#define STATUS_EFFECT_CHARGING /datum/status_effect/charging
#define STATUS_EFFECT_LUNGING /datum/status_effect/lunging

#define STATUS_EFFECT_DROPNROLL /datum/status_effect/stop_drop_roll

#define STATUS_EFFECT_HELD_UP /datum/status_effect/grouped/heldup
#define STATUS_EFFECT_HOLDUP /datum/status_effect/holdup

//#define STATUS_EFFECT_SIGILMARK /datum/status_effect/sigil_mark

#define STATUS_EFFECT_CRUSHERDAMAGETRACKING /datum/status_effect/crusher_damage //tracks total kinetic crusher damage on a target

#define STATUS_EFFECT_SYPHONMARK /datum/status_effect/syphon_mark //tracks kills for the KA death syphon module

#define STATUS_EFFECT_ADAPTIVELEARNING /datum/status_effect/adaptive_learning //tracks the total bonus damage needed to be done to target

/// Status effect given when someone uses the Give Item command to offer an item to another player.
#define STATUS_EFFECT_OFFERING_ITEM /datum/status_effect/offering_item

#define STATUS_EFFECT_RECENTLY_SUCCUMBED /datum/status_effect/recently_succumbed

#define STATUS_EFFECT_FORCED_RUMBLE /datum/status_effect/forced_rumble

#define STATUS_EFFECT_FORCED_SNEEZE /datum/status_effect/forced_sneeze

#define STATUS_EFFECT_LAVALAND_VISION /datum/status_effect/lavaland_vision

#define STATUS_EFFECT_TEMPERATURE_STABILIZE /datum/status_effect/temperature_stabilize

#define STATUS_EFFECT_COLDRESIST_RITUAL /datum/status_effect/coldresist_ritual

#define STATUS_EFFECT_ENDURE_RITUAL /datum/status_effect/endure_ritual

#define STATUS_EFFECT_POWER_RITUAL /datum/status_effect/power_ritual

/// Makes you lean on something
#define STATUS_EFFECT_LEANING /datum/status_effect/leaning

#define STATUS_EFFECT_TEMPERATURE /datum/status_effect/transient/temperature

#define STATUS_EFFECT_IMPACT_IMMUNE /datum/status_effect/impact_immune

#define STATUS_EFFECT_MAGIC_DISGUISE /datum/status_effect/magic_disguise

/// Causes the mob to become blind via the passed source
#define become_blind(source) apply_status_effect(STATUS_EFFECT_BLINDED, source)
/// Cures the mob's blindness from the passed source, removing blindness wholesale if no sources are left
#define cure_blind(source) remove_status_effect(STATUS_EFFECT_BLINDED, source)

/// Is the mob blind?
#define is_blind(...) has_status_effect(STATUS_EFFECT_BLINDED)
/// Is the mob blind from the passed source or sources?
#define is_blind_from(sources) has_status_effect_from_source(STATUS_EFFECT_BLINDED, sources)

#define set_silence_if_lower(duration) set_timed_status_effect(duration, /datum/status_effect/silenced, TRUE)
