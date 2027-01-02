/// Checks to see if a /client has fully gone through New() as a safeguard against certain operations.
/// Should return the boolean value of the fully_created var, which should be TRUE if New() has finished running. FALSE otherwise.
#define VALIDATE_CLIENT_INITIALIZATION(target) (target.fully_created)

/// Wine/Proton CID (if user hasnt changed it...)
#define DEFAULT_WINE_CLIENT_ID "4055623708"
