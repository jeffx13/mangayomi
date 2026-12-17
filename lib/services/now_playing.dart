import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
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

  /// A call or Siri took over the audio.
  interrupted,

  /// The interruption ended, and iOS says playback should resume.
  resume,

  /// The interruption ended, without that.
  interruptionEnded,

  /// Headphones or a speaker disconnected: pause, as iOS players do.
  routeLost,

  /// Another owner took over, whose sound is the one to hear now.
  replaced,
}

typedef NowPlayingHandler = void Function(
  NowPlayingCommand command,
  double? value,
);

/// iOS's Now Playing: what's playing, on the lock screen, in Control Center
/// and on headphones, with their buttons, and the interruptions and lost
/// routes that should pause it.
///
/// One owner at a time, the video player or read-aloud: a player replacing
/// another on Next takes over before the old one is disposed, so [release]
/// only acts for the current owner.
abstract final class NowPlaying {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.now_playing');
  static Object? _owner;
  static NowPlayingHandler? _onCommand;
  static bool _video = false;
  static String? _artworkKey;

  static bool get supported => isMobile && isApple;

  /// Whether something plays, which keeps the app running off the screen;
  /// known where [supported].
  static final playing = ValueNotifier(false);

  /// Makes [owner] what plays. The owner before it hears of it
  /// ([NowPlayingCommand.replaced]) on every platform, once the frame being
  /// built is done. A [video] has iOS's audio session for movies: other apps'
  /// audio stops once its sound starts, and goes on after it.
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

  /// Shows [title] and the rest. [artwork] is sent only when [artworkKey]
  /// changes; [commands] are the buttons to offer, from play, pause, toggle,
  /// skip (by [skip]), seek, next and previous.
  static void update(
    Object owner, {
    required String title,
    String? artist,
    Duration? duration,
    required Duration position,
    required double rate,
    String? artworkKey,
    Uint8List? artwork,
    required Set<String> commands,
    Duration skip = const Duration(seconds: 10),
  }) {
    if (!supported || _owner != owner) return;
    playing.value = rate > 0;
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
    }).ignore();
  }

  /// iOS's spoken-audio session while [on]: it keeps playing with the phone
  /// locked, another app open or the ring switch on silent, and pauses other
  /// apps' audio. Off, the session goes back to what it was.
  static Future<void> spokenAudio(bool on) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('spokenAudio', on);
    } catch (_) {}
  }

  /// [manga]'s cover for the lock screen: its custom cover, else its
  /// source's, fetched with [headers].
  static Future<Uint8List?> coverOf(
    Manga manga, {
    Map<String, String>? headers,
  }) async {
    final custom = manga.customCoverImage;
    if (custom != null && custom.isNotEmpty) return Uint8List.fromList(custom);
    final url = manga.imageUrl ?? '';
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

  /// [toNextVideo] keeps the audio session for another video about to claim
  /// it, else [endVideo] gives it up.
  static void release(Object owner, {bool toNextVideo = false}) {
    if (_owner != owner) return;
    _owner = null;
    _onCommand = null;
    _artworkKey = null;
    if (!supported) return;
    playing.value = false;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('clear').ignore();
    if (!toNextVideo) endVideo();
  }

  static void endVideo() {
    if (!_video || !supported) return;
    _video = false;
    _channel.invokeMethod<void>('video', false).ignore();
  }
}
