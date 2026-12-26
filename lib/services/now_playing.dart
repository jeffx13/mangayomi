import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// A request from the lock screen, Control Center or headphones, or a
/// change to the audio session.
enum NowPlayingCommand {
  play,
  pause,
  toggle,
  skipForward,
  skipBackward,
  seek,
  next,
  previous,

  /// A call, Siri or another player took over the audio.
  interrupted,

  /// The interruption ended, and playback should resume.
  resume,

  /// The interruption ended, without that.
  interruptionEnded,

  /// Headphones or a speaker disconnected: pause, as players do.
  routeLost,

  /// Another owner took over, whose sound is the one to hear now.
  replaced,
}

typedef NowPlayingHandler = void Function(
  NowPlayingCommand command,
  double? value,
);

/// The lock screen, notification and headphone buttons (NowPlaying.swift,
/// NowPlaying.kt). One owner at a time: [release] only acts for the current.
abstract final class NowPlaying {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.now_playing');
  static Object? _owner;
  static NowPlayingHandler? _onCommand;
  static bool _video = false;
  static String? _artworkKey;

  static bool get supported => isMobile && !isTv;

  /// Whether something plays, which keeps the app running off the screen;
  /// known where [supported].
  static final playing = ValueNotifier(false);

  /// The owner before hears [NowPlayingCommand.replaced] after this frame.
  /// [video] takes iOS's movie session.
  static void claim(
    Object owner,
    NowPlayingHandler onCommand, {
    bool video = false,
  }) {
    if (_owner == owner) return;
    if (_onCommand case final before?) {
      scheduleMicrotask(() => before(NowPlayingCommand.replaced, null));
    }
    _owner = owner;
    _onCommand = onCommand;
    _video = video;
    _artworkKey = null;
    if (!supported) return;
    _channel.invokeMethod<void>('video', video).ignore();
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'command') return;
      final args = call.arguments as Map;
      final command = NowPlayingCommand.values.asNameMap()[args['name']];
      if (command == null) return;
      AppLogger.log('[now playing] ${command.name}');
      onCommand(command, (args['value'] as num?)?.toDouble());
    });
  }

  /// [artwork] is sent only for a new [artworkKey]. Next and previous show on
  /// Android only; headphones and remotes send them anywhere. [sound] is a book
  /// in the player, which pauses under a map's voice as read aloud does.
  static void update(
    Object owner, {
    required String title,
    // Why it stopped, in the title's place.
    String? notice,
    String? artist,
    Duration? duration,
    required Duration position,
    required double rate,
    String? artworkKey,
    Uint8List? artwork,
    required Set<String> commands,
    Duration skip = const Duration(seconds: 10),
    bool sound = false,
  }) {
    if (!supported || _owner != owner) return;
    playing.value = rate > 0;
    if (!isApple &&
        (settingsRepository.currentOrNull?.hideNotificationContent ?? false)) {
      title = appName;
      artist = artworkKey = artwork = null;
    }
    title = notice ?? title;
    // Hold back the key until its image is loaded, or iOS would keep no image
    // under it.
    final hasArtwork = artworkKey != null && artwork != null;
    final sendArtwork = hasArtwork && artworkKey != _artworkKey;
    if (sendArtwork) _artworkKey = artworkKey;
    _channel.invokeMethod<void>('update', {
      'title': title,
      'artist': ?artist,
      if (duration != null) 'duration': duration.inMilliseconds / 1000,
      'position': position.inMilliseconds / 1000,
      'rate': rate,
      if (hasArtwork) 'artworkKey': artworkKey,
      if (sendArtwork) 'artwork': artwork,
      'commands': commands.toList(),
      'skip': skip.inSeconds.toDouble(),
      'video': _video,
      'sound': sound,
      if (!isApple) 'labels': _labels(skip.inSeconds, sound: sound),
    }).ignore();
  }

  /// What Android's buttons are called for a screen reader, and the kind of
  /// notification they are in.
  static Map<String, String> _labels(int skip, {required bool sound}) =>
      localizedMessage(
        (l10n) => {
          'channel': l10n.group_playback,
          'play': l10n.play,
          'pause': l10n.pause,
          'skipBackward': l10n.shortcut_seek_back(skip),
          'skipForward': l10n.shortcut_seek_forward(skip),
          'previous': !_video
              ? l10n.tts_previous
              : sound
              ? l10n.previous_file
              : l10n.previous_episode,
          'next': !_video
              ? l10n.tts_next
              : sound
              ? l10n.next_file
              : l10n.next_episode,
        },
      );

  /// iOS keeps a spoken-audio session playing locked and on silent, and pauses
  /// other apps.
  static Future<void> spokenAudio(bool on) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('spokenAudio', on);
    } catch (_) {}
  }

  /// [manga]'s cover for the lock screen: its custom cover, else the one
  /// picked from a tracker, else its source's, fetched with [headers].
  static Future<Uint8List?> coverOf(
    Manga manga, {
    Map<String, String>? headers,
  }) async {
    final custom = manga.customCoverImage;
    if (custom != null && custom.isNotEmpty) return Uint8List.fromList(custom);
    final url = manga.customCoverFromTracker ?? manga.imageUrl ?? '';
    if (url.isEmpty) return null;
    try {
      return await CustomExtendedNetworkImageProvider(
        url,
        headers: headers,
      ).getNetworkImageData();
    } catch (_) {
      return null;
    }
  }

  /// [toNextVideo] keeps the audio for the video about to claim it: Android
  /// lets no service start behind another app.
  static void release(Object owner, {bool toNextVideo = false}) {
    if (_owner != owner) return;
    _owner = null;
    _onCommand = null;
    _artworkKey = null;
    if (!supported) return;
    playing.value = false;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('clear', toNextVideo).ignore();
    if (!toNextVideo) endVideo();
  }

  static void endVideo() {
    if (!_video || !supported) return;
    _video = false;
    _channel.invokeMethod<void>('video', false).ignore();
  }
}
