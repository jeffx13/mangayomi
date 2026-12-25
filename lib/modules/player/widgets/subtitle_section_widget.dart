import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/widgets/search_subtitles.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:media_kit/media_kit.dart';

class SubtitleSectionWidget extends StatefulWidget {
  final Player player;
  final vid.Video video;
  final bool isLocal;
  final Chapter episode;
  final SubtitleTrack? effectiveSubtitleTrack;
  final bool Function(SubtitleTrack? candidate, SubtitleTrack? effective)
  isTrackSelected;
  final Future<void> Function(SubtitleTrack track) onSetSubtitleTrack;

  /// For a file of one's own or one found online, which is kept.
  final Future<void> Function(SubtitleTrack track) onAddSubtitleTrack;

  /// Opens when they come and how fast they run.
  final VoidCallback onTiming;
  final VoidCallback onDone;

  const SubtitleSectionWidget({
    super.key,
    required this.player,
    required this.video,
    required this.isLocal,
    required this.episode,
    required this.effectiveSubtitleTrack,
    required this.isTrackSelected,
    required this.onSetSubtitleTrack,
    required this.onAddSubtitleTrack,
    required this.onTiming,
    required this.onDone,
  });

  @override
  State<SubtitleSectionWidget> createState() => _SubtitleSectionWidgetState();
}

class _SubtitleSectionWidgetState extends State<SubtitleSectionWidget> {
  Future<void> _pick(SubtitleTrack track, {bool added = false}) async {
    try {
      await (added
          ? widget.onAddSubtitleTrack(track)
          : widget.onSetSubtitleTrack(track));
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'subtitle track');
      return;
    }
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final uniqueSubtitle = buildUniqueSubtitleOptions(
      player: widget.player,
      video: widget.video,
      isLocal: widget.isLocal,
    );
    final effective = widget.effectiveSubtitleTrack;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: [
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
                await _pick(
                  SubtitleTrack.uri(file.path!, title: file.name),
                  added: true,
                );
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
                  added: true,
                );
              } catch (_) {
                if (!context.mounted) return;
                botToast(context.l10n.error);
                widget.onDone();
              }
            },
          ),
          SettingsActionRow(
            label: context.l10n.timing,
            icon: Symbols.timer_rounded,
            onTap: widget.onTiming,
          ),
        ],
      ),
    );
  }
}
