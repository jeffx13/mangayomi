import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/utils/audio_track_label.dart';
import 'package:mangayomi/modules/anime/utils/track_list_builder.dart';
import 'package:mangayomi/modules/anime/widgets/search_subtitles.dart';
import 'package:mangayomi/modules/anime/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:media_kit/media_kit.dart';

/// The player settings sheet's "subtitle" section: delay/speed steppers plus
/// one row per available subtitle track (from the player and from the
/// source's own subtitle list), and actions to load a local file or search
/// online. Its own StatefulWidget (rather than the nested StatefulBuilder
/// this used to be) since the delay/speed steppers' displayed value is
/// local, UI-only state - the actual committed mpv property is driven by the
/// text controllers' listeners, owned by the caller.
class SubtitleSectionWidget extends StatefulWidget {
  final Player player;
  final List<vid.Video> videos;
  final bool isLocal;
  final Chapter episode;
  final SubtitleTrack? effectiveSubtitleTrack;
  final bool Function(SubtitleTrack? candidate, SubtitleTrack? effective)
  isTrackSelected;
  final Future<void> Function(SubtitleTrack track) onSetSubtitleTrack;
  final TextEditingController subDelayController;
  final TextEditingController subSpeedController;
  final VoidCallback onDone;

  const SubtitleSectionWidget({
    super.key,
    required this.player,
    required this.videos,
    required this.isLocal,
    required this.episode,
    required this.effectiveSubtitleTrack,
    required this.isTrackSelected,
    required this.onSetSubtitleTrack,
    required this.subDelayController,
    required this.subSpeedController,
    required this.onDone,
  });

  @override
  State<SubtitleSectionWidget> createState() => _SubtitleSectionWidgetState();
}

class _SubtitleSectionWidgetState extends State<SubtitleSectionWidget> {
  // The text fields are the source of truth: a typed value steps from itself.
  int get _subDelay => int.tryParse(widget.subDelayController.text) ?? 0;
  double get _subSpeed =>
      (double.tryParse(widget.subSpeedController.text) ?? 1).clamp(0.1, 10.0);

  void _setText(TextEditingController controller, String text) =>
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );

  Future<void> _pick(SubtitleTrack track) async {
    try {
      await widget.onSetSubtitleTrack(track);
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'subtitle track');
      return;
    }
    if (mounted) widget.onDone();
  }

  void _setDelay(int value) => _setText(widget.subDelayController, '$value');

  void _setSpeed(double value) => _setText(
    widget.subSpeedController,
    value.clamp(0.1, 10.0).toStringAsFixed(2),
  );

  @override
  Widget build(BuildContext context) {
    final uniqueSubtitle = buildUniqueSubtitleOptions(
      player: widget.player,
      videos: widget.videos,
      isLocal: widget.isLocal,
    );
    final effective = widget.effectiveSubtitleTrack;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: ShioriSpace.s16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.subtitle_delay_text,
                    style: TextStyle(color: context.shiori.color.fgMuted),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.reset,
                  onPressed: () {
                    _setDelay(0);
                    _setSpeed(1);
                  },
                  icon: Icon(
                    Symbols.restart_alt_rounded,
                    fill: 1,
                    color: context.shiori.color.fg,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          SettingsStepperRow(
            label: context.l10n.subtitle_delay,
            controller: widget.subDelayController,
            suffix: ' ms',
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            onDecrement: () => _setDelay(_subDelay - 50),
            onIncrement: () => _setDelay(_subDelay + 50),
            onSubmitted: (text) => _setDelay(int.tryParse(text) ?? _subDelay),
          ),
          SettingsStepperRow(
            label: context.l10n.subtitle_speed,
            controller: widget.subSpeedController,
            suffix: '×',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onDecrement: () => _setSpeed(_subSpeed - 0.01),
            onIncrement: () => _setSpeed(_subSpeed + 0.01),
            onSubmitted: (text) =>
                _setSpeed(double.tryParse(text) ?? _subSpeed),
          ),
          SettingsSectionLabel(context.l10n.tracks),
          ...uniqueSubtitle.map((sub) {
            final isNone = sub.subtitle?.id == "no";
            final title = isNone
                ? context.l10n.off
                : (sub.title ?? subtitleTrackLabel(sub.subtitle));
            final selected = isNone
                ? (effective == null || effective.id == "no")
                : widget.isTrackSelected(sub.subtitle, effective);
            return SettingsOptionRow(
              label: title,
              selected: selected,
              onTap: () => _pick(sub.subtitle!),
            );
          }),
          SettingsActionRow(
            label: context.l10n.load_own_subtitles,
            icon: Symbols.file_open_rounded,
            onTap: () async {
              try {
                final file = await FilePicker.pickFile(
                  linuxOptions: const LinuxOptions(lockParentWindow: true),
                );

                if (file == null || !context.mounted) return;
                await _pick(SubtitleTrack.uri(file.path!));
              } catch (e) {
                if (!context.mounted) return;
                botToast(context.l10n.error_with_message(e));
                widget.onDone();
              }
            },
          ),
          SettingsActionRow(
            label: context.l10n.search_subtitles,
            icon: Symbols.search_rounded,
            onTap: () async {
              try {
                final subtitle = await subtitlesSearchraggableMenu(
                  context,
                  chapter: widget.episode,
                  isLocal: widget.isLocal,
                );
                if (subtitle == null || !context.mounted) return;
                await _pick(
                  SubtitleTrack.uri(
                    subtitle.url!,
                    title: subtitle.language,
                    language: subtitle.language,
                  ),
                );
              } catch (_) {
                if (!context.mounted) return;
                botToast(context.l10n.error);
                widget.onDone();
              }
            },
          ),
        ],
      ),
    );
  }
}
