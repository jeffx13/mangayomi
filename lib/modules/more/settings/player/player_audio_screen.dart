import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/player_audio_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/language_codes.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class PlayerAudioScreen extends ConsumerStatefulWidget {
  const PlayerAudioScreen({super.key});

  @override
  ConsumerState<PlayerAudioScreen> createState() => _PlayerAudioScreenState();
}

class _PlayerAudioScreenState extends ConsumerState<PlayerAudioScreen> {
  @override
  Widget build(BuildContext context) {
    final audioPreferredLang = ref.watch(audioPreferredLangStateProvider);
    final enableAudioPitchCorrection = ref.watch(
      enableAudioPitchCorrectionStateProvider,
    );
    final audioChannel = ref.watch(audioChannelStateProvider);
    final volumeBoostCap = ref.watch(volumeBoostCapStateProvider);

    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.video_audio)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          ShioriSettingsGroup(
            children: [
              ShioriSettingRow(
                autofocus: isTv,
                title: l10n.audio_preferred_languages,
                subtitle: audioPreferredLang,
                onTap: _editPreferredLanguages,
              ),
              ShioriSwitchRow(
                title: l10n.enable_audio_pitch_correction,
                subtitle: l10n.enable_audio_pitch_correction_info,
                value: enableAudioPitchCorrection,
                onChanged: (v) => ref
                    .read(enableAudioPitchCorrectionStateProvider.notifier)
                    .set(v),
              ),
              ShioriValueRow<AudioChannel>(
                title: l10n.audio_channels,
                value: audioChannel,
                options: [
                  ShioriChoice(AudioChannel.auto, l10n.audio_channels_auto),
                  ShioriChoice(
                    AudioChannel.autoSafe,
                    l10n.audio_channels_auto_safe,
                  ),
                  ShioriChoice(AudioChannel.mono, l10n.audio_channels_mono),
                  ShioriChoice(AudioChannel.stereo, l10n.audio_channels_stereo),
                  ShioriChoice(
                    AudioChannel.reverseStereo,
                    l10n.audio_channels_reverse_stereo,
                  ),
                ],
                onChanged: (v) =>
                    ref.read(audioChannelStateProvider.notifier).set(v),
              ),
              // Elsewhere the player turns only the device's own volume.
              if (isDesktop)
                ShioriSliderRow(
                  title: l10n.volume_boost_cap,
                  saveOnEnd: true,
                  value: volumeBoostCap.toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 40,
                  defaultValue: 30,
                  onReset: () =>
                      ref.read(volumeBoostCapStateProvider.notifier).set(30),
                  resetTooltip: l10n.reset,
                  onChanged: (v) => ref
                      .read(volumeBoostCapStateProvider.notifier)
                      .set(v.round(), end: false),
                  onChangeEnd: (v) => ref
                      .read(volumeBoostCapStateProvider.notifier)
                      .set(v.round()),
                ),
              ShioriSliderRow(
                title: l10n.audio_delay,
                saveOnEnd: true,
                subtitle: l10n.audio_delay_subtitle,
                value: ref.watch(audioDelayStateProvider).toDouble(),
                min: -5000,
                max: 5000,
                divisions: 200,
                valueLabel: (v) => '${v.round()} ms',
                defaultValue: 0,
                onReset: () =>
                    ref.read(audioDelayStateProvider.notifier).set(0),
                resetTooltip: l10n.reset,
                onChanged: (v) => ref
                    .read(audioDelayStateProvider.notifier)
                    .set(v.round(), end: false),
                onChangeEnd: (v) =>
                    ref.read(audioDelayStateProvider.notifier).set(v.round()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Comma-separated 2 or 3 letter language codes, passed on to mpv's alang.
  Future<void> _editPreferredLanguages() async {
    final l10n = context.l10n;
    final codes = await showShioriPrompt(
      context,
      title: l10n.audio_preferred_languages,
      message: l10n.audio_preferred_languages_info,
      confirmLabel: l10n.ok,
      initialValue: ref.read(audioPreferredLangStateProvider),
      hint: 'en, ja',
      allowEmpty: true,
      validator: (text) {
        final bad = malformedLanguageCodes(text);
        return bad.isEmpty ? null : l10n.unknown_language_codes(bad.join(', '));
      },
    );
    if (codes == null) return;
    final cleaned = codes
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(',');
    ref.read(audioPreferredLangStateProvider.notifier).set(cleaned);
  }
}
