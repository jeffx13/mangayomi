import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:media_kit/media_kit.dart';

class PlayerShortcutPills extends StatelessWidget {
  const PlayerShortcutPills({
    super.key,
    required this.videos,
    required this.video,
    required this.player,
    required this.subtitleTrack,
    required this.audioTrack,
    required this.playbackSpeed,
    required this.fit,
    required this.onQuality,
    required this.onSubtitles,
    required this.onAudio,
    required this.onSpeed,
    required this.onSettings,
    required this.onChangeFit,
  });

  final List<vid.Video> videos;
  final ValueNotifier<VideoPrefs?> video;
  final Player player;
  final SubtitleTrack? Function() subtitleTrack;
  final AudioTrack? Function() audioTrack;
  final ValueNotifier<double> playbackSpeed;
  final ValueNotifier<BoxFit> fit;
  final ValueChanged<BuildContext> onQuality;
  final ValueChanged<BuildContext> onSubtitles;
  final ValueChanged<BuildContext> onAudio;
  final ValueChanged<BuildContext> onSpeed;
  final ValueChanged<BuildContext> onSettings;
  final VoidCallback onChangeFit;

  static const _gap = EdgeInsets.symmetric(horizontal: ShioriSpace.s4);

  @override
  Widget build(BuildContext context) {
    final hasMultipleVideos = videos.length > 1;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasMultipleVideos)
          Padding(
            padding: _gap,
            child: Builder(
              builder: (context) => ValueListenableBuilder<VideoPrefs?>(
                valueListenable: video,
                builder: (context, videoPrefs, _) {
                  final rawQuality =
                      videoPrefs?.videoTrack?.title ??
                      (videos.isNotEmpty ? videos.first.quality : '');
                  final qualityLabel = shortQualityLabel(rawQuality);
                  return PlayerPillButton(
                    icon: Symbols.hd_rounded,
                    label: qualityLabel.isNotEmpty ? qualityLabel : null,
                    tooltip: context.l10n.video_quality,
                    isCompact: isMobile,
                    onTap: () => onQuality(context),
                  );
                },
              ),
            ),
          ),

        _trackPill(
          builder: (context) {
            final subTrack = subtitleTrack();
            final isSubOff = subTrack == null || subTrack.id == 'no';
            final shortLabel = isSubOff
                ? ''
                : _shortTrackName(subtitleTrackLabel(subTrack));

            return PlayerPillButton(
              icon: Symbols.closed_caption_rounded,
              label: !isSubOff && shortLabel.isNotEmpty
                  ? shortLabel
                  : context.l10n.off,
              tooltip: context.l10n.video_subtitle,
              isCompact: isMobile,
              onTap: () => onSubtitles(context),
            );
          },
        ),

        _trackPill(
          builder: (context) {
            final track = audioTrack();
            final isAudioOff = track == null || track.id == 'no';
            // "Track 2" is whole, as no language code or title can be.
            var numbered = false;
            final name = isAudioOff
                ? ''
                : audioTrackLabel(
                    track,
                    numbered: (number) {
                      numbered = true;
                      return context.l10n.track_number(number);
                    },
                    tracks: player.state.tracks.audio,
                  );
            final shortLabel = numbered
                ? name.split(' · ').first
                : _shortTrackName(name);
            final hasMultipleAudios =
                player.state.tracks.audio.length > 1 ||
                videos.any((v) => (v.audios?.length ?? 0) > 1);

            if (!hasMultipleAudios && shortLabel.isEmpty) {
              return const SizedBox.shrink();
            }

            return PlayerPillButton(
              icon: Symbols.graphic_eq_rounded,
              label: shortLabel.isNotEmpty ? shortLabel : null,
              tooltip: context.l10n.video_audio,
              isCompact: isMobile,
              onTap: () => onAudio(context),
            );
          },
        ),

        Padding(
          padding: _gap,
          child: Builder(
            builder: (context) => ValueListenableBuilder<double>(
              valueListenable: playbackSpeed,
              builder: (context, speed, _) => PlayerPillButton(
                icon: Symbols.slow_motion_video_rounded,
                label: speedText(speed),
                tooltip: context.l10n.playback_speed,
                isCompact: isMobile,
                onTap: () => onSpeed(context),
              ),
            ),
          ),
        ),

        Padding(
          padding: _gap,
          child: ValueListenableBuilder<BoxFit>(
            valueListenable: fit,
            builder: (context, fit, _) => PlayerPillButton(
              icon: Symbols.aspect_ratio_rounded,
              label: fitLabel(context.l10n, fit),
              tooltip: context.l10n.video_fit,
              isCompact: isMobile,
              onTap: onChangeFit,
            ),
          ),
        ),

        Padding(
          padding: _gap,
          child: Builder(
            builder: (btnContext) => PlayerPillButton(
              icon: Symbols.settings_rounded,
              tooltip: context.l10n.settings,
              isCompact: isMobile,
              onTap: () => onSettings(btnContext),
            ),
          ),
        ),
      ],
    );
  }

  /// A pill that rebuilds whenever mpv reports a track change.
  Widget _trackPill({required WidgetBuilder builder}) => Padding(
    padding: _gap,
    child: Builder(
      builder: (context) => StreamBuilder<Track>(
        stream: player.stream.track,
        builder: (context, _) => builder(context),
      ),
    ),
  );

  String _shortTrackName(String rawName) =>
      rawName.isNotEmpty && rawName != 'None' ? shortTrackLabel(rawName) : '';
}
