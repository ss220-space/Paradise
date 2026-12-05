/// Signal for getting the survival series of a crew member, appends the value to the list (mob/living/user, list/survival_series)
#define COMSIG_GET_SURVIVAL_SERIES "get_survival_series"

/// Persistent achievement data key that stores the survival series
#define SURVIVAL_SERIES_AWARD /datum/award/score/survival_series
/// Survival series needed for one extra skill point
#define SURVIVAL_SERIES_PER_SKILL_POINT 5
/// Survival series needed for one extra loadout point
#define SURVIVAL_SERIES_PER_LOADOUT_POINT 10

/// Get survival series by signal, defaults to 0 if no one handled the signal
#define GET_SURVIVAL_SERIES(user, survival_series) var/survival_series = 0;\
	if(user){\
		var/list/survival_series##_s = list();\
		SEND_SIGNAL(user, COMSIG_GET_SURVIVAL_SERIES, (survival_series##_s));\
		for(var/m_series in (survival_series##_s)){\
			survival_series = m_series;\
		}\
	}
