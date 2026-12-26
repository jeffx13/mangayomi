import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';

/// Why [device] cannot play the video.
String castBlockerText(
  AppLocalizations l10n,
  (CastBlocker, String) blocker,
  String device, {
  bool sound = false,
}) => switch (blocker.$1) {
  CastBlocker.torrent => l10n.cast_torrent,
  CastBlocker.separateAudio => l10n.cast_separate_audio,
  CastBlocker.container || CastBlocker.videoCodec when sound =>
    l10n.cast_format_sound(device, blocker.$2),
  CastBlocker.container ||
  CastBlocker.videoCodec => l10n.cast_format(device, blocker.$2),
  CastBlocker.audioCodec => l10n.cast_format_sound(device, blocker.$2),
};

String castProblemText(
  AppLocalizations l10n,
  CastProblem problem, {
  bool sound = false,
}) {
  final device = problem.device;
  return switch (problem.kind) {
    CastProblemKind.blocked => castBlockerText(
      l10n,
      problem.blocker!,
      device,
      sound: sound,
    ),
    CastProblemKind.unreachable => l10n.cast_unreachable(device),
    CastProblemKind.unplayable =>
      sound ? l10n.cast_unplayable_file(device) : l10n.cast_unplayable(device),
    CastProblemKind.lost => l10n.cast_lost(device),
    CastProblemKind.stopped => l10n.cast_ended(device),
    CastProblemKind.soundOnly => l10n.cast_sound_only(device),
    CastProblemKind.noNetwork => l10n.cast_no_network,
  };
}

/// What the TV is doing with the video.
String castStateText(AppLocalizations l10n, CastController cast) {
  final device = cast.device;
  return switch (cast.phase) {
    CastPhase.connecting when !cast.loading => l10n.cast_connecting(device),
    CastPhase.reconnecting => l10n.cast_reconnecting(device),
    _ when cast.loading || cast.buffering => l10n.cast_loading(device),
    _ => l10n.cast_playing_on(device),
  };
}
