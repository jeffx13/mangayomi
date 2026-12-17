import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/anime/utils/player_sleep.dart';
import 'package:mangayomi/modules/anime/utils/temporary_playback_speed.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/modules/anime/providers/state_provider.dart';
import 'package:mangayomi/modules/anime/utils/video_prefs.dart';
import 'package:mangayomi/modules/anime/widgets/subtitle_setting_widget.dart';
import 'package:mangayomi/modules/anime/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/modules/anime/utils/player_labels.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';

/// The player settings sheet's "video quality" section: one row per
/// available quality, selecting it (unless it's already active) via
/// [onSelect]. [currentVideo] is read once, not reactively - this section is
/// rebuilt fresh each time it's opened, same as the original inline builder.
class VideoQualitySectionWidget extends StatelessWidget {
  final List<VideoPrefs> videoQuality;
  final bool isLocal;
  final String localQualityLabel;
  final VideoPrefs? currentVideo;
  final void Function(VideoPrefs quality) onSelect;
  final VoidCallback onDone;

  const VideoQualitySectionWidget({
    super.key,
    required this.videoQuality,
    required this.isLocal,
    required this.localQualityLabel,
    required this.currentVideo,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: videoQuality.map((quality) {
          final selected =
              currentVideo!.videoTrack!.title == quality.videoTrack!.title ||
              isLocal;
          return SettingsOptionRow(
            label: isLocal ? localQualityLabel : quality.videoTrack!.title!,
            selected: selected,
            onTap: () {
              if (currentVideo?.videoTrack?.id == quality.videoTrack?.id) {
                onDone();
                return;
              }
              onSelect(quality);
              onDone();
            },
          );
        }).toList(),
      ),
    );
  }
}

/// The player settings sheet's "chapters" section, one row per chapter mark.
class ChaptersSectionWidget extends StatelessWidget {
  final List<(String, int)> chapterMarks;
  final ValueListenable<int?> currentChapterMark;
  final void Function(int milliseconds) onSeek;
  final VoidCallback onDone;

  const ChaptersSectionWidget({
    super.key,
    required this.chapterMarks,
    required this.currentChapterMark,
    required this.onSeek,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: currentChapterMark,
      builder: (context, current, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
        child: Column(
          children: chapterMarks.asMap().entries.map((entry) {
            final index = entry.key;
            final mark = entry.value;
            return SettingsOptionRow(
              label: mark.$1,
              hint: Duration(milliseconds: mark.$2).label(),
              selected: current == index,
              onTap: () {
                onSeek(mark.$2);
                onDone();
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// What the sleep timer is set to: see [PlayerSleep].
String sleepLabel(AppLocalizations l10n, int? minutes) => switch (minutes) {
  null => l10n.off,
  PlayerSleep.endOfEpisode => l10n.sleep_episode_end,
  _ => l10n.duration_minutes(minutes),
};

class SleepSectionWidget extends StatelessWidget {
  const SleepSectionWidget({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
    child: ValueListenableBuilder<int?>(
      valueListenable: playerSleep,
      builder: (context, current, _) => Column(
        children: [
          for (final minutes in const [
            null,
            PlayerSleep.endOfEpisode,
            15,
            30,
            45,
            60,
          ])
            SettingsOptionRow(
              label: sleepLabel(context.l10n, minutes),
              selected: current == minutes,
              onTap: () {
                playerSleep.set(minutes);
                onDone();
              },
            ),
        ],
      ),
    ),
  );
}

/// The player settings sheet's "playback speed" section.
class SpeedSectionWidget extends StatelessWidget {
  static const speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.50, 1.75, 2.0];

  final ValueListenable<double> playbackSpeed;
  final ValueChanged<double> onSelect;
  final VoidCallback onDone;

  const SpeedSectionWidget({
    super.key,
    required this.playbackSpeed,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: speeds.map((speed) {
          return ValueListenableBuilder<double>(
            valueListenable: playbackSpeed,
            builder: (context, current, _) => SettingsOptionRow(
              label: temporaryPlaybackSpeedLabel(speed),
              selected: current == speed,
              onTap: () {
                onSelect(speed);
                onDone();
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// The player settings sheet's "video fit" section.
class FitSectionWidget extends StatelessWidget {
  final ValueListenable<BoxFit> fit;
  final ValueChanged<BoxFit> onSelect;
  final VoidCallback onDone;

  const FitSectionWidget({
    super.key,
    required this.fit,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: videoFits.map((f) {
          return ValueListenableBuilder<BoxFit>(
            valueListenable: fit,
            builder: (context, current, _) => SettingsOptionRow(
              label: fitLabel(context.l10n, f),
              selected: current == f,
              onTap: () {
                onSelect(f);
                onDone();
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// The player settings sheet's "shaders" section (mpv GLSL shader presets).
class ShadersSectionWidget extends StatelessWidget {
  static const shaderModes = [
    ("Anime4K: Mode A (Fast)", "set_anime_a"),
    ("Anime4K: Mode B (Fast)", "set_anime_b"),
    ("Anime4K: Mode C (Fast)", "set_anime_c"),
    ("Anime4K: Mode A+A (Fast)", "set_anime_aa"),
    ("Anime4K: Mode B+B (Fast)", "set_anime_bb"),
    ("Anime4K: Mode C+A (Fast)", "set_anime_ca"),
    ("Anime4K: Mode A (HQ)", "set_anime_hq_a"),
    ("Anime4K: Mode B (HQ)", "set_anime_hq_b"),
    ("Anime4K: Mode C (HQ)", "set_anime_hq_c"),
    ("Anime4K: Mode A+A (HQ)", "set_anime_hq_aa"),
    ("Anime4K: Mode B+B (HQ)", "set_anime_hq_bb"),
    ("Anime4K: Mode C+A (HQ)", "set_anime_hq_ca"),
    ("AMD FSR", "set_fsr"),
    ("Luma Upscaling", "set_luma"),
    ("Qualcomm Snapdragon GSR", "set_snapdragon"),
    ("NVIDIA Image Scaling", "set_nvidia"),
  ];
  static const _clearShaders = "clear_anime";

  final ValueListenable<String> selectedShader;
  final void Function(String scriptMessageArg) onSelect;
  final VoidCallback onDone;

  const ShadersSectionWidget({
    super.key,
    required this.selectedShader,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: selectedShader,
      builder: (context, selected, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
        child: Column(
          children: [
            for (final mode in shaderModes)
              SettingsOptionRow(
                label: mode.$1,
                selected: selected == mode.$1,
                onTap: () {
                  onSelect(mode.$2);
                  onDone();
                },
              ),
            SettingsOptionRow(
              label: context.l10n.clear_shaders,
              selected: false,
              onTap: () {
                onSelect(_clearShaders);
                onDone();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The player settings sheet's "statistics" section (mpv stats overlay
/// pages). Not really selectable state - each row just fires an mpv
/// script-binding - so unlike the others, no row is ever shown checked.
class StatsSectionWidget extends StatelessWidget {
  static const statsPages = 5;

  final void Function(String scriptBindingArg) onSelect;
  final VoidCallback onDone;

  const StatsSectionWidget({
    super.key,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: [
          for (var page = 0; page <= statsPages; page++)
            SettingsOptionRow(
              label: page == 0
                  ? context.l10n.stats_toggle
                  : context.l10n.stats_page(page),
              selected: false,
              onTap: () {
                onSelect(
                  page == 0
                      ? 'stats/display-stats-toggle'
                      : 'stats/display-page-$page',
                );
                onDone();
              },
            ),
        ],
      ),
    );
  }
}

/// The player settings sheet's "custom buttons" section (user-defined mpv
/// script-message shortcuts).
class CustomButtonsSectionWidget extends StatelessWidget {
  final ValueListenable<List<CustomButton>?> customButtons;
  final void Function(CustomButton button) onSelect;
  final VoidCallback onDone;

  const CustomButtonsSectionWidget({
    super.key,
    required this.customButtons,
    required this.onSelect,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CustomButton>?>(
      valueListenable: customButtons,
      builder: (context, buttons, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
        child: Column(
          children: (buttons ?? []).map((btn) {
            return SettingsOptionRow(
              label: btn.title!,
              selected: false,
              onTap: () {
                onSelect(btn);
                onDone();
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// The player settings sheet's "appearance" section: the ASS-subtitle
/// override switch (only when libass is in use) plus the shared subtitle
/// appearance controls (font, color, position...).
class AppearanceSectionWidget extends ConsumerWidget {
  final bool useLibass;
  final bool hasSubtitleTrack;

  const AppearanceSectionWidget({
    super.key,
    required this.useLibass,
    required this.hasSubtitleTrack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // With libass, the style below only applies while the switch is on.
    final styleInUse =
        !useLibass || ref.watch(overrideAssSubtitlesStateProvider);
    return Column(
      children: [
        if (useLibass) ...[
          Consumer(
            builder: (context, ref, _) {
              final overrideAss = ref.watch(overrideAssSubtitlesStateProvider);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                ),
                child: ShioriSwitchRow(
                  value: overrideAss,
                  title: context.l10n.override_ass_subtitles,
                  subtitle: context.l10n.override_ass_subtitles_info,
                  onChanged: (val) {
                    ref
                        .read(subtitleSettingsStateProvider.notifier)
                        .setOverrideAss(val);
                  },
                ),
              );
            },
          ),
          Divider(height: 1, color: context.shiori.color.hairline),
        ],
        ExcludeFocus(
          excluding: !styleInUse,
          child: IgnorePointer(
            ignoring: !styleInUse,
            child: Opacity(
              opacity: styleInUse ? 1 : Alphas.disabled,
              child: SubtitleAppearanceWidget(
                hasSubtitleTrack: hasSubtitleTrack,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
