import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_keys_rows.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_layer.dart';
import 'package:mangayomi/modules/player/widgets/player_settings_sections.dart';
import 'package:mangayomi/modules/player/widgets/settings/number_wheel.dart';
import 'package:mangayomi/modules/player/widgets/skip_amount_setting.dart';
import 'package:mangayomi/modules/player/widgets/speed_slider.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/platform_utils.dart';

List<ShioriChoice<T>> _choices<T>(List<T> values, String Function(T) name) => [
  for (final v in values) ShioriChoice(v, name(v)),
];

class PlayerPlaybackSettings extends ConsumerStatefulWidget {
  const PlayerPlaybackSettings({super.key});

  @override
  ConsumerState<PlayerPlaybackSettings> createState() =>
      _PlayerPlaybackSettingsState();
}

class _PlayerPlaybackSettingsState
    extends ConsumerState<PlayerPlaybackSettings> {
  @override
  Widget build(BuildContext context) {
    final defaultSkipIntroLength = ref.watch(
      defaultSkipIntroLengthStateProvider,
    );
    final l10n = context.l10n;
    return Column(
      children: [
        // On a television, the player made for a remote or the desktop one.
        if (isTv)
          ShioriSwitchRow(
            autofocus: true,
            icon: Symbols.smart_display_rounded,
            title: l10n.tv_player_beta,
            subtitle: l10n.tv_player_beta_subtitle,
            value: ref.watch(tvPlayerStyleProvider),
            onChanged: (v) => ref.read(tvPlayerStyleProvider.notifier).set(v),
          ),
        ShioriSettingsGroup(
          children: [
            SpeedSlider(
              title: l10n.default_playback_speed_length,
              speed: ref.watch(defaultPlayBackSpeedStateProvider),
              usual: 1,
              onSelect: (v) =>
                  ref.read(defaultPlayBackSpeedStateProvider.notifier).set(v),
            ),
            const SkipAmountSetting(),
            ShioriSettingRow(
              title: l10n.skip_button_jumps,
              value: clockTime(Duration(seconds: defaultSkipIntroLength)),
              trailing: defaultSkipIntroLength == 85
                  ? null
                  : IconButton(
                      tooltip: l10n.reset,
                      icon: const Icon(Symbols.restart_alt_rounded),
                      onPressed: () => ref
                          .read(defaultSkipIntroLengthStateProvider.notifier)
                          .set(85),
                    ),
              onTap: () async {
                final length = await pickTime(
                  context,
                  title: l10n.skip_button_jumps,
                  value: defaultSkipIntroLength,
                  from: 1,
                  to: 255,
                );
                if (length == null || !mounted) return;
                ref
                    .read(defaultSkipIntroLengthStateProvider.notifier)
                    .set(length);
              },
            ),
            ShioriValueRow<int>(
              title: l10n.markEpisodeAsSeenSetting,
              value: ref.watch(markEpisodeAsSeenTypeStateProvider),
              options: _choices([70, 75, 80, 85, 90, 95, 100], (v) => '$v%'),
              onChanged: (v) =>
                  ref.read(markEpisodeAsSeenTypeStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.autoplay_next,
              value: ref.watch(autoPlayNextEpisodeProvider),
              onChanged: (v) =>
                  ref.read(autoPlayNextEpisodeProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.autoplay_next_file,
              subtitle: l10n.autoplay_next_file_info,
              value: ref.watch(autoPlayNextFileProvider),
              onChanged: (v) =>
                  ref.read(autoPlayNextFileProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.scrub_pictures,
              subtitle: l10n.scrub_pictures_info,
              value: ref.watch(scrubPicturesStateProvider),
              onChanged: (v) =>
                  ref.read(scrubPicturesStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.skip_stream_ads,
              subtitle: l10n.skip_stream_ads_info,
              value: ref.watch(skipStreamAdsStateProvider),
              onChanged: (v) =>
                  ref.read(skipStreamAdsStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.auto_server,
              subtitle: l10n.auto_server_info,
              value: ref.watch(autoServerStateProvider),
              onChanged: (v) =>
                  ref.read(autoServerStateProvider.notifier).set(v),
            ),
            if (isMobile && !isTv)
              ShioriValueRow<int>(
                title: l10n.mobile_data_quality,
                value: ref.watch(mobileDataHeightStateProvider),
                options: [
                  ShioriChoice(0, l10n.mobile_data_as_given),
                  for (final height in const [1080, 720, 480])
                    ShioriChoice(height, '${height}p'),
                ],
                onChanged: (v) =>
                    ref.read(mobileDataHeightStateProvider.notifier).set(v),
              ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.openings_endings,
          children: [
            ShioriSwitchRow(
              title: l10n.enable_auto_skip,
              subtitle: l10n.enable_auto_skip_info,
              value: ref.watch(enableAutoSkipStateProvider),
              onChanged: (v) =>
                  ref.read(enableAutoSkipStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.aniskip,
              subtitle: l10n.aniskip_about,
              value: ref.watch(enableAniSkipStateProvider),
              onChanged: (v) =>
                  ref.read(enableAniSkipStateProvider.notifier).set(v),
            ),
            ShioriValueRow<int>(
              title: l10n.aniskip_button_timeout,
              value: ref.watch(aniSkipTimeoutLengthStateProvider),
              options: _choices([5, 6, 7, 8, 9, 10], l10n.seconds_short),
              onChanged: (v) =>
                  ref.read(aniSkipTimeoutLengthStateProvider.notifier).set(v),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.episode_details,
          children: [
            ShioriSwitchRow(
              title: l10n.web_episode_info,
              subtitle: l10n.web_episode_info_info,
              value: ref.watch(webEpisodeInfoStateProvider),
              onChanged: (v) =>
                  ref.read(webEpisodeInfoStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.blur_unwatched_pictures,
              subtitle: l10n.blur_unwatched_pictures_info,
              value: ref.watch(blurUnwatchedPicturesStateProvider),
              onChanged: (v) =>
                  ref.read(blurUnwatchedPicturesStateProvider.notifier).set(v),
            ),
          ],
        ),
      ],
    );
  }
}

/// Named apart from the model's PlayerSubtitleSettings.
class PlayerSubtitleSettingsTab extends ConsumerWidget {
  const PlayerSubtitleSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final useLibass = ref.watch(useLibassStateProvider);
    return Column(
      children: [
        ShioriSettingsGroup(
          children: [
            ShioriValueRow<Locale>(
              title: l10n.default_subtitle_language,
              searchHint: l10n.search,
              noMatchesLabel: l10n.no_result,
              value: ref.watch(defaultSubtitleLangStateProvider),
              options: _choices(
                AppLocalizations.supportedLocales,
                (locale) => languageName(context, locale.toLanguageTag()),
              ),
              onChanged: (v) => ref
                  .read(defaultSubtitleLangStateProvider.notifier)
                  .setLocale(v),
            ),
            ShioriSwitchRow(
              title: l10n.subtitles_on_by_default,
              subtitle: l10n.subtitles_on_by_default_info,
              value: ref.watch(subtitlesOnByDefaultStateProvider),
              onChanged: (v) =>
                  ref.read(subtitlesOnByDefaultStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.use_libass,
              subtitle: l10n.use_libass_info,
              value: useLibass,
              onChanged: (v) =>
                  ref.read(useLibassStateProvider.notifier).set(v),
            ),
          ],
        ),
        const SubtitleSearchRows(),
        ShioriSettingsGroup(
          title: l10n.subtitle_appearance,
          children: [
            AppearanceSectionWidget(
              useLibass: useLibass,
              hasSubtitleTrack: true,
            ),
          ],
        ),
      ],
    );
  }
}

class PlayerScreenSettings extends ConsumerWidget {
  const PlayerScreenSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ShioriSettingsGroup(
      children: [
        ShioriSwitchRow(
          title: l10n.full_screen_player,
          subtitle: isLinuxWayland ? l10n.fullscreen_wayland_info : null,
          value: ref.watch(fullScreenPlayerStateProvider),
          onChanged: (v) =>
              ref.read(fullScreenPlayerStateProvider.notifier).set(v),
        ),
        if (!isDesktop && !isTv)
          ShioriSwitchRow(
            title: l10n.forceLandscapeMode,
            value: ref.watch(forceLandscapePlayerStateProvider),
            onChanged: (v) =>
                ref.read(forceLandscapePlayerStateProvider.notifier).set(v),
          ),
        ShioriSwitchRow(
          title: l10n.remember_player_volume,
          subtitle: l10n.remember_player_volume_subtitle,
          value: ref.watch(rememberPlayerVolumeStateProvider),
          onChanged: (v) =>
              ref.read(rememberPlayerVolumeStateProvider.notifier).set(v),
        ),
        if (!isDesktop && !isTv)
          ShioriSwitchRow(
            title: l10n.remember_player_brightness,
            value: ref.watch(rememberPlayerBrightnessStateProvider),
            onChanged: (v) =>
                ref.read(rememberPlayerBrightnessStateProvider.notifier).set(v),
          ),
        if (isMobile && !isTv) ...[
          ShioriSwitchRow(
            title: l10n.pip_on_leave,
            subtitle: l10n.pip_on_leave_info,
            value: ref.watch(pipOnLeaveStateProvider),
            onChanged: (v) => ref.read(pipOnLeaveStateProvider.notifier).set(v),
          ),
          ShioriSwitchRow(
            title: l10n.keep_audio_in_background,
            subtitle: l10n.keep_audio_in_background_info,
            value: ref.watch(keepAudioInBackgroundStateProvider),
            onChanged: (v) =>
                ref.read(keepAudioInBackgroundStateProvider.notifier).set(v),
          ),
        ],
      ],
    );
  }
}

/// The comments' look, without a series' delay, which the player keeps.
class PlayerCommentSettings extends StatelessWidget {
  const PlayerCommentSettings({super.key});

  @override
  Widget build(BuildContext context) => const DanmakuSettingsSection();
}
