import 'dart:io';

import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/services/http/m_client.dart' show hasWebView;
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';

/// One setting, or settings screen, that the search in Settings can find.
class SettingsEntry {
  const SettingsEntry({
    required this.title,
    this.subtitle,
    required this.section,
    required this.route,
    this.group,
    this.extra,
  });

  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations)? subtitle;

  /// The screen the setting lives on, shown as its path.
  final String Function(AppLocalizations) section;

  /// The titled group on that screen that contains it, if any.
  final String Function(AppLocalizations)? group;
  final String route;

  /// What the route needs to open the right place, such as a section.
  final Object? extra;
}

/// Every setting the search can find, by the screen that holds it.
///
/// Built from the titles of the settings screens' rows; a new row is found
/// once it is listed here, under the platforms its screen shows it on.
/// test/modules/more/settings_index_test.dart checks that every route still
/// exists and that no settings row is left out.
final settingsIndex = <SettingsEntry>[
  SettingsEntry(
    title: (l) => l.default_category,
    subtitle: (l) => l.default_category_description,
    section: (l) => l.categories,
    route: '/categories',
    extra: (false, 0),
  ),
  SettingsEntry(
    title: (l) => l.general,
    section: (l) => l.general,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.auto_library_update,
    subtitle: (l) => l.auto_library_update_when,
    section: (l) => l.general,
    group: (l) => l.library,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.library_update_restrictions,
    subtitle: (l) => l.library_update_restrictions_subtitle,
    section: (l) => l.general,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.auto_library_update_wifi_only,
    subtitle: (l) => l.auto_library_update_wifi_only_subtitle,
    section: (l) => l.general,
    group: (l) => l.library,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.dns_over_https,
    section: (l) => l.general,
    group: (l) => l.group_network,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.dns_provider,
    section: (l) => l.general,
    group: (l) => l.group_network,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.default_user_agent,
    section: (l) => l.general,
    group: (l) => l.group_network,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.onboarding_replay,
    subtitle: (l) => l.onboarding_replay_subtitle,
    section: (l) => l.general,
    group: (l) => l.advanced,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.cloudflare_bypass_proxy,
    section: (l) => l.general,
    group: (l) => l.group_network,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.memory_overlay,
    subtitle: (l) => l.memory_overlay_subtitle,
    section: (l) => l.general,
    group: (l) => l.advanced,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.show_nav_double_tap_tooltip,
    subtitle: (l) => l.show_nav_double_tap_tooltip_subtitle,
    section: (l) => l.general,
    group: (l) => l.other,
    route: '/general',
  ),
  // Discord presence runs on desktop only.
  if (isDesktop) ...[
    SettingsEntry(
      title: (l) => l.enable_discord_rpc,
      section: (l) => l.general,
      group: (l) => l.group_discord,
      route: '/general',
    ),
    SettingsEntry(
      title: (l) => l.hide_discord_rpc_incognito,
      section: (l) => l.general,
      group: (l) => l.group_discord,
      route: '/general',
    ),
    SettingsEntry(
      title: (l) => l.rpc_show_reading_watching_progress,
      section: (l) => l.general,
      group: (l) => l.group_discord,
      route: '/general',
    ),
    SettingsEntry(
      title: (l) => l.rpc_show_title,
      section: (l) => l.general,
      group: (l) => l.group_discord,
      route: '/general',
    ),
    SettingsEntry(
      title: (l) => l.rpc_show_cover_image,
      section: (l) => l.general,
      group: (l) => l.group_discord,
      route: '/general',
    ),
  ],
  SettingsEntry(
    title: (l) => l.custom_doh_url,
    section: (l) => l.general,
    route: '/general',
  ),
  SettingsEntry(
    title: (l) => l.appearance,
    section: (l) => l.appearance,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.pure_black_dark_mode,
    section: (l) => l.appearance,
    group: (l) => l.theme,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.tint_surfaces_with_palette,
    subtitle: (l) => l.tint_surfaces_with_palette_subtitle,
    section: (l) => l.appearance,
    group: (l) => l.theme,
    route: '/appearance',
  ),
  if (isTv)
    SettingsEntry(
      title: (l) => l.tv_home_beta,
      section: (l) => l.appearance,
      group: (l) => l.group_navigation,
      route: '/appearance',
    ),
  SettingsEntry(
    title: (l) => l.app_ui_scale,
    subtitle: (l) => l.app_ui_scale_subtitle,
    section: (l) => l.appearance,
    group: (l) => l.group_interface,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.floating_navigation_bar,
    subtitle: (l) => l.floating_navigation_bar_description,
    section: (l) => l.appearance,
    group: (l) => l.group_navigation,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.show_updates_badge,
    subtitle: (l) => l.show_updates_badge_description,
    section: (l) => l.appearance,
    group: (l) => l.group_navigation,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.reorder_navigation,
    subtitle: (l) => l.reorder_navigation_description,
    section: (l) => l.appearance,
    group: (l) => l.group_navigation,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.app_language,
    section: (l) => l.appearance,
    group: (l) => l.group_interface,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.font,
    section: (l) => l.appearance,
    group: (l) => l.group_interface,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.relative_timestamp,
    section: (l) => l.appearance,
    group: (l) => l.timestamp,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.date_format,
    section: (l) => l.appearance,
    group: (l) => l.timestamp,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.reorder_navigation,
    section: (l) => l.reorder_navigation,
    route: '/customNavigationSettings',
  ),
  if (isTv)
    SettingsEntry(
      title: (l) => l.anime_only_tv_layout,
      section: (l) => l.reorder_navigation,
      route: '/customNavigationSettings',
    ),
  SettingsEntry(
    title: (l) => l.group_nav_destinations,
    subtitle: (l) => l.group_nav_destinations_subtitle,
    section: (l) => l.reorder_navigation,
    route: '/customNavigationSettings',
  ),
  SettingsEntry(
    title: (l) => l.reader,
    section: (l) => l.reader,
    route: '/readerMode',
  ),
  SettingsEntry(
    title: (l) => l.default_reading_mode,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.scale_type,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.background_color,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.page_preload_amount,
    subtitle: (l) => l.page_preload_amount_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.double_tap_animation_speed,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.fullscreen,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.animate_page_transitions,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.crop_borders,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.navigate_to_pan,
    subtitle: (l) => l.navigate_to_pan_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.webtoon_disable_zoom_out,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.webtoon_double_tap_zoom_enabled,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.show_page_gaps,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.keep_screen_on,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.mark_duplicate_chapters_read,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.skip_read_chapters,
    subtitle: (l) => l.skip_read_chapters_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.skip_filtered_chapters,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.skip_duplicate_chapters,
    subtitle: (l) => l.skip_duplicate_chapters_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.show_page_number,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  if (readerOrientationSupported)
    SettingsEntry(
      title: (l) => l.reader_orientation,
      section: (l) => l.reader,
      route: '/readerSettingsSection',
      extra: 0,
    ),
  if (ScreenBrightness.isSupported)
    SettingsEntry(
      title: (l) => l.screen_brightness,
      section: (l) => l.reader,
      route: '/readerSettingsSection',
      extra: 0,
    ),
  SettingsEntry(
    title: (l) => l.split_wide_pages,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.split_tall_images,
    subtitle: (l) => l.split_tall_images_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.dual_page_invert,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.dual_page_rotate_to_fit,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.dual_page_rotate_to_fit_invert,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.double_page_single_first_page,
    subtitle: (l) => l.double_page_single_first_page_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.double_page_auto,
    subtitle: (l) => l.double_page_auto_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.landscape_zoom,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.zoom_start_position,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.zoom_start_left,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.zoom_start_right,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.zoom_start_center,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 1,
  ),
  SettingsEntry(
    title: (l) => l.use_page_tap_zones,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.navigation_layout,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.tapping_inversion,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.tapping_inversion_none,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.tapping_inversion_horizontal,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.tapping_inversion_vertical,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.tapping_inversion_both,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.reader_hide_threshold,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.reader_hide_threshold_highest,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.reader_hide_threshold_high,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.reader_hide_threshold_low,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.reader_hide_threshold_lowest,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.show_navigation_overlay_on_start,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  if (VolumeKeys.isSupported) ...[
    SettingsEntry(
      title: (l) => l.volume_keys_paging,
      section: (l) => l.reader,
      route: '/readerSettingsSection',
      extra: 2,
    ),
    SettingsEntry(
      title: (l) => l.volume_keys_inverted,
      section: (l) => l.reader,
      route: '/readerSettingsSection',
      extra: 2,
    ),
  ],
  SettingsEntry(
    title: (l) => l.flash_on_page_change,
    subtitle: (l) => l.flash_on_page_change_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.flash_color,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.flash_interval('…'),
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.flash_duration('…'),
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 2,
  ),
  SettingsEntry(
    title: (l) => l.chapter_swipe_start,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 3,
  ),
  SettingsEntry(
    title: (l) => l.chapter_swipe_end,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 3,
  ),
  SettingsEntry(
    title: (l) => l.internal_player,
    section: (l) => l.internal_player,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.internal_player,
    subtitle: (l) => l.internal_player_info,
    section: (l) => l.internal_player,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.default_subtitle_language,
    section: (l) => l.internal_player,
    group: (l) => l.group_subtitles,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.markEpisodeAsSeenSetting,
    section: (l) => l.internal_player,
    group: (l) => l.group_playback,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.default_skip_intro_length,
    section: (l) => l.internal_player,
    group: (l) => l.group_playback,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.default_skip_forward_skip_length,
    section: (l) => l.internal_player,
    group: (l) => l.group_playback,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.default_playback_speed_length,
    section: (l) => l.internal_player,
    group: (l) => l.group_playback,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.subtitles_on_by_default,
    subtitle: (l) => l.subtitles_on_by_default_info,
    section: (l) => l.internal_player,
    group: (l) => l.group_subtitles,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.use_libass,
    subtitle: (l) => l.use_libass_info,
    section: (l) => l.internal_player,
    group: (l) => l.group_subtitles,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.enable_auto_skip,
    subtitle: (l) => l.enable_auto_skip_info,
    section: (l) => l.internal_player,
    group: (l) => l.openings_endings,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.aniskip,
    subtitle: (l) => l.aniskip_info,
    section: (l) => l.internal_player,
    group: (l) => l.openings_endings,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.aniskip_button_timeout,
    section: (l) => l.internal_player,
    group: (l) => l.openings_endings,
    route: '/playerMode',
  ),
  SettingsEntry(
    title: (l) => l.full_screen_player,
    subtitle: (l) => l.full_screen_player_info,
    section: (l) => l.internal_player,
    group: (l) => l.group_screen,
    route: '/playerMode',
  ),
  if (!isDesktop)
    SettingsEntry(
      title: (l) => l.forceLandscapeMode,
      subtitle: (l) => l.forceLandscapeModeSubtitle,
      section: (l) => l.internal_player,
      group: (l) => l.group_screen,
      route: '/playerMode',
    ),
  SettingsEntry(
    title: (l) => l.remember_player_volume,
    subtitle: (l) => l.remember_player_volume_subtitle,
    section: (l) => l.internal_player,
    group: (l) => l.group_screen,
    route: '/playerMode',
  ),
  if (isMobile)
    SettingsEntry(
      title: (l) => l.pip_on_leave,
      subtitle: (l) => l.pip_on_leave_info,
      section: (l) => l.internal_player,
      group: (l) => l.group_screen,
      route: '/playerMode',
    ),
  if (!isDesktop)
    SettingsEntry(
      title: (l) => l.remember_player_brightness,
      section: (l) => l.internal_player,
      group: (l) => l.group_screen,
      route: '/playerMode',
    ),
  SettingsEntry(
    title: (l) => l.player,
    section: (l) => l.player,
    route: '/playerOverview',
  ),
  if (isDesktop)
    SettingsEntry(
      title: (l) => l.keyboard_shortcuts,
      subtitle: (l) => l.settings_keyboard_shortcuts_summary,
      section: (l) => l.keyboard_shortcuts,
      route: '/keyboardShortcuts',
    ),
  if (isTv)
    SettingsEntry(
      title: (l) => l.tv_player_beta,
      section: (l) => l.player,
      route: '/playerOverview',
    ),
  SettingsEntry(
    title: (l) => l.decoder,
    section: (l) => l.decoder,
    route: '/playerDecoderScreen',
  ),
  SettingsEntry(
    title: (l) => l.enable_hardware_accel,
    subtitle: (l) => l.enable_hardware_accel_info,
    section: (l) => l.decoder,
    route: '/playerDecoderScreen',
  ),
  SettingsEntry(
    title: (l) => l.hwdec,
    section: (l) => l.decoder,
    route: '/playerDecoderScreen',
  ),
  if (Platform.isAndroid)
    SettingsEntry(
      title: (l) => l.enable_gpu_next,
      subtitle: (l) => l.enable_gpu_next_info,
      section: (l) => l.decoder,
      route: '/playerDecoderScreen',
    ),
  SettingsEntry(
    title: (l) => l.debanding,
    section: (l) => l.decoder,
    route: '/playerDecoderScreen',
  ),
  SettingsEntry(
    title: (l) => l.use_yuv420p,
    subtitle: (l) => l.use_yuv420p_info,
    section: (l) => l.decoder,
    route: '/playerDecoderScreen',
  ),
  SettingsEntry(
    title: (l) => l.video_audio,
    section: (l) => l.video_audio,
    route: '/playerAudioScreen',
  ),
  SettingsEntry(
    title: (l) => l.audio_preferred_languages,
    subtitle: (l) => l.audio_preferred_languages_info,
    section: (l) => l.video_audio,
    route: '/playerAudioScreen',
  ),
  SettingsEntry(
    title: (l) => l.enable_audio_pitch_correction,
    subtitle: (l) => l.enable_audio_pitch_correction_info,
    section: (l) => l.video_audio,
    route: '/playerAudioScreen',
  ),
  SettingsEntry(
    title: (l) => l.audio_channels,
    section: (l) => l.video_audio,
    route: '/playerAudioScreen',
  ),
  SettingsEntry(
    title: (l) => l.audio_delay,
    subtitle: (l) => l.audio_delay_subtitle,
    section: (l) => l.video_audio,
    route: '/playerAudioScreen',
  ),
  SettingsEntry(
    title: (l) => l.advanced,
    section: (l) => l.advanced,
    route: '/playerAdvancedScreen',
  ),
  SettingsEntry(
    title: (l) => l.enable_mpv,
    section: (l) => l.advanced,
    route: '/playerAdvancedScreen',
  ),
  SettingsEntry(
    title: (l) => l.mpv_redownload,
    subtitle: (l) => l.mpv_redownload_info,
    section: (l) => l.advanced,
    route: '/playerAdvancedScreen',
  ),
  SettingsEntry(
    title: (l) => l.downloads,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.only_on_wifi,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.keep_screen_on_while_downloading,
    subtitle: isIOS ? (l) => l.keep_screen_on_while_downloading_subtitle : null,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_video_quality,
    subtitle: (l) => l.download_video_quality_subtitle,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.save_as_cbz_archive,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.delete_download_after_reading,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_new_chapters,
    subtitle: (l) => l.download_new_chapters_subtitle,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_ahead,
    subtitle: (l) => l.download_ahead_subtitle,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_ahead_watching,
    subtitle: (l) => l.download_ahead_watching_subtitle,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.allow_concurrent_downloads,
    subtitle: (l) => l.allow_concurrent_downloads_subtitle,
    section: (l) => l.downloads,
    group: (l) => l.download_queue,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.concurrent_downloads,
    section: (l) => l.downloads,
    group: (l) => l.download_queue,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_delay,
    subtitle: (l) => l.download_delay_subtitle,
    section: (l) => l.downloads,
    group: (l) => l.download_queue,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_location,
    subtitle: (l) => l.download_location_info,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.add_local_folder,
    section: (l) => l.downloads,
    group: (l) => l.local_folder,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.rescan_local_folder,
    section: (l) => l.downloads,
    group: (l) => l.local_folder,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.name,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.local_folder_structure,
    section: (l) => l.downloads,
    group: (l) => l.local_folder,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.delete,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.tracking,
    section: (l) => l.tracking,
    route: '/track',
  ),
  SettingsEntry(
    title: (l) => l.updateProgressAfterReading,
    section: (l) => l.tracking,
    route: '/track',
  ),
  SettingsEntry(
    title: (l) => l.syncing,
    section: (l) => l.syncing,
    route: '/sync',
  ),
  SettingsEntry(
    title: (l) => l.sync_server,
    section: (l) => l.syncing,
    group: (l) => l.services,
    route: '/sync',
  ),
  SettingsEntry(
    title: (l) => l.sync_on,
    section: (l) => l.syncing,
    group: (l) => l.sync_section_general,
    route: '/sync',
  ),
  SettingsEntry(
    title: (l) => l.sync_auto,
    section: (l) => l.syncing,
    group: (l) => l.sync_section_general,
    route: '/sync',
  ),
  SettingsEntry(
    title: (l) => l.browse,
    section: (l) => l.browse,
    route: '/browseS',
  ),
  if (isTv)
    SettingsEntry(
      title: (l) => l.anime_only_beta,
      section: (l) => l.browse,
      route: '/browseS',
    ),
  SettingsEntry(
    title: (l) => l.manga_extensions_repo,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.manage_manga_repo_urls,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.anime_extensions_repo,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.manage_anime_repo_urls,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.novel_extensions_repo,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.manage_novel_repo_urls,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.check_for_extension_updates,
    subtitle: (l) => l.check_for_extension_updates_subtitle,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.create_backup,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.restore_backup,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.roll_back_last_change,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.backup_frequency,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.backup_location,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.encrypt_backups,
    subtitle: (l) => l.encrypt_backups_info,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.compression_level,
    section: (l) => l.data_and_storage,
    group: (l) => l.backup_and_restore,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.missing_source_check_title,
    subtitle: (l) => l.missing_source_check_subtitle,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.merge_manga_title,
    subtitle: (l) => l.merge_manga_subtitle,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.delete_source_title,
    subtitle: (l) => l.delete_source_subtitle,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.clear_chapter_and_episode_cache,
    section: (l) => l.data_and_storage,
    group: (l) => l.storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.clear_chapter_or_episode_cache_on_app_launch,
    section: (l) => l.data_and_storage,
    group: (l) => l.storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.clean_database,
    subtitle: (l) => l.clean_database_desc,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.clear_library,
    subtitle: (l) => l.clear_library_desc,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.clear_local_library,
    subtitle: (l) => l.clear_local_library_desc,
    section: (l) => l.data_and_storage,
    route: '/dataAndStorage',
  ),
  SettingsEntry(
    title: (l) => l.auto_extensions_updates,
    subtitle: (l) => l.auto_extensions_updates_subtitle,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.developer_mode,
    subtitle: (l) => l.developer_mode_subtitle,
    section: (l) => l.browse,
    group: (l) => l.extensions,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.only_include_pinned_sources,
    section: (l) => l.browse,
    group: (l) => l.global_search,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.nsfw_sources_show,
    section: (l) => l.browse,
    group: (l) => l.nsfw_sources,
    route: '/browseS',
  ),
  SettingsEntry(
    title: (l) => l.clear_all_sources,
    section: (l) => l.browse,
    group: (l) => l.group_cleanup,
    route: '/browseS',
  ),
  if (!Platform.isLinux)
    SettingsEntry(
      title: (l) => l.security,
      section: (l) => l.security,
      route: '/security',
    ),
  if (!Platform.isLinux)
    SettingsEntry(
      title: (l) => l.app_lock,
      subtitle: (l) => l.app_lock_description,
      section: (l) => l.security,
      route: '/security',
    ),
  if (!Platform.isLinux)
    SettingsEntry(
      title: (l) => l.app_lock_delay,
      section: (l) => l.security,
      route: '/security',
    ),
  if (Platform.isAndroid || Platform.isIOS)
    SettingsEntry(
      title: (l) => l.secure_screen,
      subtitle: (l) => l.secure_screen_subtitle,
      section: (l) => l.security,
      route: '/security',
    ),
  if (Platform.isAndroid)
    SettingsEntry(
      title: (l) => l.hide_notification_content,
      subtitle: (l) => l.hide_notification_content_subtitle,
      section: (l) => l.security,
      route: '/security',
    ),
  if (Platform.isLinux)
    SettingsEntry(
      title: (l) => l.external_browser,
      section: (l) => l.general,
      group: (l) => l.group_network,
      route: '/general',
    ),
  SettingsEntry(
    title: (l) => l.dark_mode,
    section: (l) => l.appearance,
    group: (l) => l.theme,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.follow_system_theme,
    section: (l) => l.appearance,
    group: (l) => l.theme,
    route: '/appearance',
  ),
  SettingsEntry(
    title: (l) => l.color_blend_level,
    section: (l) => l.appearance,
    group: (l) => l.theme,
    route: '/appearance',
  ),
  if (!Platform.isAndroid && mihonRuntimeAvailable) ...[
    SettingsEntry(
      title: (l) => l.android_proxy_server_mihon,
      subtitle: (l) => l.android_proxy_server_mihon_description,
      section: (l) => l.browse,
      group: (l) => l.extensions,
      route: '/browseS',
    ),
    SettingsEntry(
      title: (l) => l.install_location,
      section: (l) => l.browse,
      group: (l) => l.extensions,
      route: '/extensionServer',
    ),
    SettingsEntry(
      title: (l) => l.detect_files_in_selected_folder,
      section: (l) => l.browse,
      group: (l) => l.extensions,
      route: '/extensionServer',
    ),
    SettingsEntry(
      title: (l) => l.set_proxy_address,
      subtitle: (l) => l.android_proxy_description,
      section: (l) => l.browse,
      group: (l) => l.extensions,
      route: '/extensionServer',
    ),
  ],
  SettingsEntry(
    title: (l) => l.include_danmaku,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.delete_after_reading_slot,
    subtitle: (l) => l.delete_after_reading_slot_subtitle,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.delete_bookmarked_after_reading,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.add_new_books_to,
    section: (l) => l.downloads,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_new_chapters_included,
    section: (l) => l.downloads,
    group: (l) => l.auto_download,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.download_new_chapters_excluded,
    section: (l) => l.downloads,
    group: (l) => l.auto_download,
    route: '/downloads',
  ),
  SettingsEntry(
    title: (l) => l.custom_buttons,
    subtitle: (l) => l.custom_buttons_info,
    section: (l) => l.player,
    route: '/customButtonScreen',
  ),
  if (isDesktop)
    SettingsEntry(
      title: (l) => l.volume_boost_cap,
      section: (l) => l.video_audio,
      route: '/playerAudioScreen',
    ),
  if (Platform.isIOS)
    SettingsEntry(
      title: (l) => l.keep_audio_in_background,
      subtitle: (l) => l.keep_audio_in_background_info,
      section: (l) => l.internal_player,
      route: '/playerMode',
    ),
  SettingsEntry(
    title: (l) => l.webtoon_side_padding,
    section: (l) => l.reader,
    group: (l) => l.reading_mode_webtoon,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.warn_missing_chapters,
    subtitle: (l) => l.warn_missing_chapters_subtitle,
    section: (l) => l.reader,
    route: '/readerSettingsSection',
    extra: 0,
  ),
  SettingsEntry(
    title: (l) => l.device_sync,
    section: (l) => l.syncing,
    route: '/deviceSync',
  ),
  SettingsEntry(
    title: (l) => l.local_tracking,
    subtitle: (l) => l.local_tracking_desc,
    section: (l) => l.tracking,
    route: '/track',
  ),
  SettingsEntry(
    title: (l) => l.manage_trackers,
    section: (l) => l.tracking,
    route: '/manageTrackers',
  ),
  SettingsEntry(
    title: (l) => l.novel_reader,
    section: (l) => l.novel_reader,
    route: '/novelReaderMode',
  ),
  // The book reader's options, or the old reader's where no web view can show
  // a book's page.
  for (final title
      in hasWebView
          ? [
              (AppLocalizations l) => l.theme,
              (AppLocalizations l) => l.font_size,
              (AppLocalizations l) => l.book_font,
              (AppLocalizations l) => l.book_font_zh,
              (AppLocalizations l) => l.book_view_books,
              (AppLocalizations l) => l.book_view_web,
              (AppLocalizations l) => l.book_stop_at_chapter_ends,
              (AppLocalizations l) => l.book_page_turn,
              (AppLocalizations l) => l.book_two_pages,
              (AppLocalizations l) => l.book_taps,
              (AppLocalizations l) => l.book_line_spacing,
              (AppLocalizations l) => l.book_margins,
              (AppLocalizations l) => l.book_line_length,
              (AppLocalizations l) => l.book_character_spacing,
              (AppLocalizations l) => l.book_word_spacing,
              (AppLocalizations l) => l.book_paragraphs,
              (AppLocalizations l) => l.book_justify,
              (AppLocalizations l) => l.book_hyphenate,
              (AppLocalizations l) => l.book_bold,
              (AppLocalizations l) => l.book_publisher_styles,
              (AppLocalizations l) => l.book_horizontal_text,
              (AppLocalizations l) => l.book_line_guide,
              (AppLocalizations l) => l.book_show_page,
              (AppLocalizations l) => l.book_show_pages_left,
              (AppLocalizations l) => l.book_show_time_left,
              (AppLocalizations l) => l.book_show_percent,
            ]
          : [
              (AppLocalizations l) => l.theme,
              (AppLocalizations l) => l.font_size,
              (AppLocalizations l) => l.line_height,
              (AppLocalizations l) => l.padding,
              (AppLocalizations l) => l.text_align,
              (AppLocalizations l) => l.reading_mode,
              (AppLocalizations l) => l.page_mode,
              (AppLocalizations l) => l.show_scroll_percentage,
              (AppLocalizations l) => l.auto_scroll,
              (AppLocalizations l) => l.remove_extra_paragraph_spacing,
            ])
    SettingsEntry(
      title: title,
      section: (l) => l.novel_reader,
      route: '/novelReaderMode',
    ),
  for (final title in [
    (AppLocalizations l) => l.book_dictionary_en,
    (AppLocalizations l) => l.book_dictionary_zh,
    (AppLocalizations l) => l.book_translator,
    (AppLocalizations l) => l.book_translate_into,
    (AppLocalizations l) => l.book_pronunciation,
  ])
    SettingsEntry(
      title: title,
      section: (l) => l.novel_reader,
      group: (l) => l.book_lookup,
      route: '/novelReaderMode',
    ),
  SettingsEntry(
    title: (l) => l.anki_settings,
    section: (l) => l.vocabulary,
    route: '/vocabulary',
  ),
  // Read aloud, where the device supports it.
  if (!Platform.isLinux) ...[
    SettingsEntry(
      title: (l) => l.tts_speed,
      section: (l) => l.novel_reader,
      group: (l) => l.book_read_aloud,
      route: '/novelReaderMode',
    ),
    SettingsEntry(
      title: (l) => l.tts_pitch,
      section: (l) => l.novel_reader,
      group: (l) => l.book_read_aloud,
      route: '/novelReaderMode',
    ),
    SettingsEntry(
      title: (l) => l.tts_read_on,
      section: (l) => l.novel_reader,
      group: (l) => l.book_read_aloud,
      route: '/novelReaderMode',
    ),
    SettingsEntry(
      title: (l) => l.tts_language,
      section: (l) => l.novel_reader,
      group: (l) => l.book_read_aloud,
      route: '/novelReaderMode',
    ),
  ],
];
