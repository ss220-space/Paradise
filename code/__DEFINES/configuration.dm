//config files
#define CONFIG_GET(X) global.config.Get(/datum/config_entry/##X)
#define CONFIG_SET(X, Y) global.config.Set(/datum/config_entry/##X, ##Y)

#define CONFIG_MAPS_FILE "maps.txt"

//flags
/// can't edit
#define CONFIG_ENTRY_LOCKED (1<<0)
/// can't see value
#define CONFIG_ENTRY_HIDDEN (1<<1)
/// A hidden secret: tracked config files leave it empty, or show `CONFIG_SECRET_PLACEHOLDER` on a commented-out line (`tools/ci/check_config_keys.py`)
#define CONFIG_ENTRY_SECRET ((1<<2) | CONFIG_ENTRY_HIDDEN)
/// The example value tracked config files show for a secret; a secret string entry refuses it, so a copied example line leaves the feature off
#define CONFIG_SECRET_PLACEHOLDER "CHANGEME"

/// Force the config directory to be something other than "config"
#define OVERRIDE_CONFIG_DIRECTORY_PARAMETER "config-directory"

// Config entry types
#define VALUE_MODE_NUM 0
#define VALUE_MODE_TEXT 1
#define VALUE_MODE_FLAG 2

#define KEY_MODE_TEXT 0
#define KEY_MODE_TYPE 1

#define ASSET_TRANSPORT_WEBROOT "webroot"

/// The SQL version required by this version of the code
#define SQL_VERSION 40
