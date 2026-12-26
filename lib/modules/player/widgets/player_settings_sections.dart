import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/player/widgets/speed_slider.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_color_editor.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_setting_widget.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';

/// [currentVideo] is read once: the section is built anew each time.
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
    this.footer = const [],
  });

  /// What stands under the servers.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: [
          ...videoQuality.map((quality) {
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
          }),
          ...footer,
        ],
      ),
    );
  }
}

/// The player settings sheet's "chapters" section of a video, one row per
/// chapter mark.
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
          children: [
            for (final (index, mark) in chapterMarks.indexed)
              SettingsOptionRow(
                label: mark.$1,
                hint: Duration(milliseconds: mark.$2).label(),
                selected: current == index,
                onTap: () {
                  onSeek(mark.$2);
                  onDone();
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// What a remote sets the sleep timer to from a list, each with its name.
List<(String, Sleep?)> sleepChoices(
  AppLocalizations l10n,
  List<SleepStop> stops, {
  required bool sound,
}) => [
  (l10n.off, null),
  for (final minutes in const [15, 30, 45, 60])
    (l10n.duration_minutes(minutes), Sleep.after(Duration(minutes: minutes))),
  for (final stop in stops)
    (
      switch (stop.end) {
        SleepEnd.chapter => l10n.book_sleep_chapter_end,
        SleepEnd.file when sound => l10n.sleep_file_end,
        SleepEnd.file => l10n.sleep_episode_end,
      },
      Sleep.at(stop.end, length: stop.length, left: stop.left),
    ),
];

/// Whether [choice] is what the timer was set to, however much of it is left.
bool isSleepSet(Sleep? choice, Sleep? set) =>
    choice?.end == set?.end &&
    (choice == null
        ? set == null
        : set != null && (choice.end != null || choice.length == set.length));

/// A list for a remote; elsewhere a panel stands over the bar.
class SleepSectionWidget extends StatelessWidget {
  const SleepSectionWidget({
    super.key,
    required this.stops,
    required this.sound,
    required this.onSet,
    required this.onDone,
  });

  final List<SleepStop> Function() stops;

  /// Whether what plays is a file of sound.
  final bool sound;
  final ValueChanged<Sleep?> onSet;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
    child: ValueListenableBuilder<Sleep?>(
      valueListenable: playerSleep,
      builder: (context, set, _) => Column(
        children: [
          for (final (name, choice) in sleepChoices(
            context.l10n,
            stops(),
            sound: sound,
          ))
            SettingsOptionRow(
              label: name,
              selected: isSleepSet(choice, set),
              onTap: () {
                onSet(choice);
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
      child: ValueListenableBuilder<double>(
        valueListenable: playbackSpeed,
        builder: (context, current, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final speed in speedChoices(current))
              SettingsOptionRow(
                label: speedText(speed),
                selected: current == speed,
                onTap: () {
                  onSelect(speed);
                  onDone();
                },
              ),
            SpeedSlider(speed: current, onSelect: onSelect),
          ],
        ),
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

/// Each row only runs a script binding, so none is ever shown checked.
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

/// The ASS override switch, only with libass, above the subtitle look.
class AppearanceSectionWidget extends ConsumerWidget {
  final bool useLibass;
  final bool hasSubtitleTrack;
  final VoidCallback? onColor;

  const AppearanceSectionWidget({
    super.key,
    required this.useLibass,
    required this.hasSubtitleTrack,
    this.onColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // With libass, the style below only applies while the switch is on.
    final styleInUse =
        !useLibass || ref.watch(overrideAssSubtitlesStateProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (useLibass) ...[
          ShioriSwitchRow(
            value: styleInUse,
            title: context.l10n.override_ass_subtitles,
            subtitle: context.l10n.override_ass_subtitles_info,
            onChanged: (val) => ref
                .read(subtitleSettingsStateProvider.notifier)
                .setOverrideAss(val),
          ),
          Divider(height: 1, color: context.shiori.color.hairline),
        ],
        SubtitleAppearanceWidget(
          hasSubtitleTrack: hasSubtitleTrack,
          inUse: styleInUse,
          onColor: onColor,
        ),
      ],
    );
  }
}

/// The subtitle's look under the picture it changes, the colors a tap further.
class SubtitleLookPanel extends StatefulWidget {
  const SubtitleLookPanel({
    super.key,
    required this.useLibass,
    required this.hasSubtitleTrack,
  });

  final bool useLibass;
  final bool hasSubtitleTrack;

  @override
  State<SubtitleLookPanel> createState() => _SubtitleLookPanelState();
}

class _SubtitleLookPanelState extends State<SubtitleLookPanel> {
  bool _colors = false;
  var _target = SubtitleColorTarget.text;

  @override
  Widget build(BuildContext context) => PicturePanel(
    title: _colors ? context.l10n.color : context.l10n.subtitle_appearance,
    onBack: _colors ? () => setState(() => _colors = false) : null,
    children: _colors
        ? [
            const SubtitlePreview(),
            SubtitleColorEditor(
              target: _target,
              onTarget: (target) => setState(() => _target = target),
            ),
          ]
        : [
            AppearanceSectionWidget(
              useLibass: widget.useLibass,
              hasSubtitleTrack: widget.hasSubtitleTrack,
              onColor: () => setState(() => _colors = true),
            ),
          ],
  );
}
