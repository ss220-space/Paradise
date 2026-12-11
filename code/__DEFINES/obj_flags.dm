// If you want some flags for object USE THIS INSTEAD OF flags OR flags_2

// Flags for the obj_flags var on /obj

/// Does this object prevent same-direction things from being built on it?
#define BLOCKS_CONSTRUCTION_DIR (1<<0)
/// Should this object block z falling from loc?
#define BLOCK_Z_OUT_DOWN (1<<1)
/// Should this object block z uprise from loc?
#define BLOCK_Z_OUT_UP (1<<2)
/// Should this object block z falling from above?
#define BLOCK_Z_IN_DOWN (1<<3)
/// Should this object block z uprise from below?
#define BLOCK_Z_IN_UP (1<<4)
/// Objects will not leave any components after being destroyed
#define NODECONSTRUCT (1<<5)
/// Objects will ignore item attacks
#define IGNORE_HITS (1<<6)
/// Objects will ignore blob_act
#define IGNORE_BLOB_ACT (1<<7)
/// Admin possession yes/no
#define DANGEROUS_POSSESSION (1<<8)
/// Flag which tells an object to hang onto an support atom on late initialize. Usefull only during mapload and supported by some atoms only
#define MOUNT_ON_LATE_INITIALIZE (1<<9)
/// Object has been affected by a cryptographic sequencer (EMAG) disabling it or causing other malicious effects
#define EMAGGED (1<<10)
/// Object has been affected by /obj/item/card/cmag and now causing some fun
#define CMAGGED (1<<11)
/// Object with flag cannot be EMAGed
#define NO_EMAG (1<<12)

// Flags for the item_flags var on /obj/item

/// Items is currently being removed from the inventory.
#define BEING_REMOVED (1<<0)
/// Is this item equipped into an inventory slot or hand of a mob? used for tooltips
#define IN_INVENTORY (1<<1)
/// Is this item inside a storage object?
#define IN_STORAGE (1<<2)
/**
 * for all things that are technically items but don't want to be treated as such, given on a case-by-case basis
 * examples of use are hand items, omni-toolsets, non-limb limbs (hand eater, mounted chainsaw, many null rods), borg modules, bodyparts, organs, etc.
 * This is used for general exclusion, such as preventing insertions into other items
 * Basically, these aren't "real" items. <= wow thanks for the fucking insight sherlock
*/
#define ABSTRACT (1<<3)
/// This flags makes it so an item cannot be picked up in hands
#define NOPICKUP (1<<4)
/// When dropped, it calls qdel on itself
#define DROPDEL (1<<5)
/// Prevents from sharpening item with whetstone
#define NOSHARPENING (1<<6)
/// If an item has this flag, it will slow you, but only if in hands.
#define SLOWS_WHILE_IN_HAND (1<<7)
/// When an item has this it will skip all the procedures in default /obj/item/proc/attack() and /obj/item/proc/attack_obj()
#define NOBLUDGEON (1<<8)
/// When dropped, it wont have a randomized pixel_x/pixel_y
#define NO_PIXEL_RANDOM_DROP (1<<9)
/// Whether any slowdowns applied by the item are ignored
#define IGNORE_SLOWDOWN (1<<10)
/// Applies HEARING_PROTECTION_MINOR if present, helmet or ear items ONLY!
#define BANGPROTECT_MINOR (1<<11)
/// Applies HEARING_PROTECTION_TOTAL if present, helmet or ear items ONLY!
#define BANGPROTECT_TOTAL (1<<12)
/// Stops you from putting things like an RCD or other items into an ORM or protolathe for materials.
#define NO_MAT_REDEMPTION (1<<13)
/// An item worn in the ear slots will heal your ears each Life() tick, even if normally your ears would be too damaged to heal.
#define HEALS_EARS (1<<14)
/// An item will allow its usage even when UI is blocked but user is conscious, not incapacitated and has no hands blocked trait.
#define DENY_UI_BLOCKED (1<<15)
/// When an item has this it produces no "X has been hit by Y with Z" message in the default /mob/living/proc/send_item_attack_message()
#define SKIP_ATTACK_MESSAGE (1<<16)
/// Checks whether the item was upgraded with a speed potion
#define SPEEDPOTION_APPLIED (1<<17)
/// If an item has had its /datum/element/weapon_description initialized or not.
#define WEAPON_DESCRIPTION_INITIALIZED (1<<18)
/// Has contextual screentips when HOVERING OVER OTHER objects
#define ITEM_HAS_CONTEXTUAL_SCREENTIPS (1<<19)
/// Whether or not this atom is storing contents for a disassociated storage object
#define HAS_DISASSOCIATED_STORAGE_1 (1<<15)

// Flags for the clothing_flags var on /obj/item/clothing

/// Prevents usage of syringes, parapens and hypos if the external suit or helmet (if targeting head) has this flag
#define THICKMATERIAL (1<<0)
/// Used for external suit or helmet to stop pressure damage
#define STOPSPRESSUREDAMAGE (1<<1)
/// Used for masks and helmets to allow internals usage
#define MASKINTERNALS (1<<2)
/// Blocks the effect that chemical clouds would have on a mob, mask and helmets ONLY!
#define BLOCK_GAS_SMOKE_EFFECT (1<<3)
/// Prevents pepper spray effects, mask and helmets ONLY!
#define PEPPERPROOF (1<<4)
/// Whether this item ignores any manipulations with slowdown variable, like slime speed potions
#define FIXED_SLOWDOWN (1<<5)
/// Checks for finger coverage, prevents damage from nettles
#define FINGERS_COVERED (1<<6)
/// prevents from placing on plasmaman helmet or modsuit hat holder
#define STACKABLE_HELMET_EXEMPT (1<<7)
/// Usable as casting clothes by wizards (matters for suits, glasses and headwear)
#define CASTING_CLOTHES (1<<8)
/// Headgear/helmet allows internals
#define HEADINTERNALS (1<<9)
/// Prevents masks from getting adjusted from enabling internals
#define INTERNALS_ADJUST_EXEMPT (1<<10)

/// Flags for the pod_flags var on /obj/structure/closet/supplypod
#define FIRST_SOUNDS (1<<0) // If it shouldn't play sounds the first time it lands, used for reverse mode

#define HUMAN_HOLDER (1<<0)

#define ALIEN_HOLDER (1<<1)
