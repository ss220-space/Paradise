//Current Paycheck values. Linked to prices in vendors.
/// Paygrade for Assistants and Prisoners.
#define PAYCHECK_MIN 50
/// Paygrade for Interns of all kinds.
#define PAYCHECK_LOWER 150
/// Paygrade for all regular crew members.
#define PAYCHECK_CREW 250
/// Paygrade for Heads of Staff and some low-tier VIPs.
#define PAYCHECK_COMMAND 400
/// Paygrade for Captain and some high-tier VIPs.
#define PAYCHECK_MAX 750

/// start-up capital
#define EXTRA_MONEY 10000
/// Number of salary cycles reserved on top of the station default threshold.
#define DEFAULT_RESUME_PAYROLLS 2


/// The name for the default type of money used in the code.
// Fair warning that these defines at present are not used in all tgui, static descriptions, or any varible names or comments
/// The symbol for the default type of money used in the code.
#define MONEY_SYMBOL "cr"
/// The name for the default type of money used in the code.
#define MONEY_NAME "credits"
#define MONEY_NAME_SINGULAR "credit"
#define MONEY_NAME_CAPITALIZED "Credits"
// Due to the ways macros work, I cant just directly use credit\s.
// You will need to verify there is no loose use cases of credit\s.
// As of present there is none left floating around.
#define MONEY_NAME_AUTOPURAL(amount) "credit[##amount == 1 ? "" : "s"]"

#define SUBSCRIPTION_KEY(name, type) "[type]_[name]"

