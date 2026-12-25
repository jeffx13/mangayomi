import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:media_kit/media_kit.dart';

/// The audio delay, then the player's and the source's audio tracks.
class AudioSectionWidget extends StatelessWidget {
  final List<VideoPrefs> audioOptions;
  final AudioTrack? effectiveAudioTrack;
  final bool Function(AudioTrack? candidate, AudioTrack? effective)
  isTrackSelected;
  final Future<void> Function(AudioTrack track) onSelect;
  final VoidCallback onDone;

  /// The audio delay in milliseconds, as text; null for a file of sound,
  /// which has no picture to be late for.
  final TextEditingController? audioDelayController;

  const AudioSectionWidget({
    super.key,
    required this.audioOptions,
    required this.effectiveAudioTrack,
    required this.isTrackSelected,
    required this.onSelect,
    required this.onDone,
    this.audioDelayController,
  });

  static void _stepDelay(TextEditingController delay, int by) {
    final text = '${(int.tryParse(delay.text) ?? 0) + by}';
    delay.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        children: [
          if (audioDelayController case final delay?)
            SettingsStepperRow(
              label: context.l10n.audio_delay,
              controller: delay,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              onDecrement: () => _stepDelay(delay, -50),
              onIncrement: () => _stepDelay(delay, 50),
            ),
          ...audioOptions.map((aud) {
            final isNone = aud.audio?.id == "no";
            final title = isNone
                ? context.l10n.off
                : (aud.title ?? audioTrackLabel(aud.audio));
            final selected = isNone
                ? (effectiveAudioTrack == null ||
                      effectiveAudioTrack!.id == "no")
                : isTrackSelected(aud.audio, effectiveAudioTrack);
            return SettingsOptionRow(
              label: title,
              selected: selected,
              onTap: () async {
                try {
                  await onSelect(aud.audio!);
                } catch (e, stack) {
                  toastError(e, stack: stack, source: 'audio track');
                  return;
                }
                if (context.mounted) onDone();
              },
            );
          }),
        ],
      ),
    );
  }
}
