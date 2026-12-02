// Include unit test files in this module in this ifdef

// Sort in alphabetical order, please!
// Use the website if you can't do it yourself. https://spiskin.ru/scripts/sort_alphabet

#ifdef TEST_RUNNER
#include "_unit_test.dm"
#include "_map_per_tile_test.dm"
#include "test_runner.dm"
#endif

#ifdef UNIT_TESTS
#include "test_achievements.dm"
#include "test_admin_verb_unique_names.dm"
#include "test_announcements.dm"
#include "test_asset_smart_cache.dm"
#include "test_atmos_readonly_air.dm"
#include "test_blob_overmind_lists.dm"
#include "test_camera_chunk_leftovers.dm"
#include "test_chameleon_random_look.dm"
#include "test_components.dm"
#include "test_create_and_destroy.dm"
#include "test_detect_room.dm"
#include "test_disposal_suck_air.dm"
#include "test_dropdel_item_drop.dm"
#include "test_eflowers_summons.dm"
#include "test_elements.dm"
#include "test_emotes.dm"
#include "test_flick_overlay_client_refs.dm"
#include "test_get_turf_pixel.dm"
#include "test_greyscale_config.dm"
#include "test_hard_delete_client_refs.dm"
#include "test_http_request_options.dm"
#include "test_init_sanity.dm"
#include "test_leak_fixes.dm"
#include "test_log_folder_download.dm"
#include "test_map_templates.dm"
#include "test_modsuit.dm"
#include "test_missing_icons.dm"
#include "test_orphaned_genturf.dm"
#include "test_paintings.dm"
#include "test_portagrav.dm"
#include "test_push_deleted_movable.dm"
#include "test_plane_double_transform.dm"
#include "test_plane_dupe_detector.dm"
#include "test_radio_broadcast_receivers.dm"
#include "test_reaction_subtype_amount.dm"
#include "test_reagent_id_typos.dm"
#include "test_security_levels.dm"
#include "test_shuttle_dock_air.dm"
#include "test_shuttle_dock_light.dm"
#include "test_shuttle_mobile_once.dm"
#include "test_spawn_humans.dm"
#include "test_spritesheets.dm"
#include "test_sql.dm"
#include "test_stack_zero_amount.dm"
#include "test_station_traits.dm"
#include "test_status_effect_ids.dm"
#include "test_subsystem_base_fire.dm"
#include "test_subsystem_flags.dm"
#include "test_subsystem_init.dm"
#include "test_subsystem_metric_sanity.dm"
#include "test_tgui_create_message.dm"
#include "test_timer_sanity.dm"
#include "test_topic_log_masks_key.dm"
#include "test_touch_records.dm"
#include "test_tts_seeds_explorer_refs.dm"
#include "test_tts_silero.dm"
#include "test_turret_last_target.dm"
#include "test_uid_pin.dm"
#include "test_vampire_rally_thralls.dm"
#include "test_vampire_thrall_removal.dm"
#include "test_vsz_guard.dm"
#include "test_washing.dm"
#endif

#ifdef REFERENCE_TRACKING_DEBUG //Don't try and parse this file if ref tracking isn't turned on. IE: don't parse ref tracking please mr linter
#include "test_find_reference_sanity.dm"
#include "test_gc_failures.dm"
#endif

#ifdef MAP_TESTS
#include "test_map_tests.dm"
#endif
