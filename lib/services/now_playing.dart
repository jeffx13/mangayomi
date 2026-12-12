import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// What the lock screen, Control Center or headphones asked for, or what
/// happened to the sound.
enum NowPlayingCommand {
  play,
  pause,
  toggle,
  skipForward,
  skipBackward,
  seek,
  next,
  previous,

  /// A call or Siri took the sound.
  interrupted,

  /// It gave it back, and iOS says playback should go on.
  resume,

  /// It gave it back, without that.
  interruptionEnded,

  /// Headphones or a speaker went away: pause, as iOS players do.
  routeLost,
}

typedef NowPlayingHandler = void Function(
  NowPlayingCommand command,
  double? value,
);

/// iOS's Now Playing: what plays, on the lock screen, in Control Center and
/// on headphones, and their buttons; with the interruptions and lost routes
/// that should pause it.
///
/// One owner at a time, the video player or read-aloud: a player replacing
/// another on Next takes over before the old one is disposed, so [release]
/// acts only for the current owner.
abstract final class NowPlaying {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.now_playing');
  static Object? _owner;
  static String? _artworkKey;

  static bool get supported => Platform.isIOS;

  static void claim(Object owner, NowPlayingHandler onCommand) {
    if (!supported) return;
    _owner = owner;
    _artworkKey = null;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'command') return;
      final args = call.arguments as Map;
      final command = NowPlayingCommand.values.asNameMap()[args['name']];
      if (command == null) return;
      AppLogger.log('[now playing] ${command.name}');
      onCommand(command, (args['value'] as num?)?.toDouble());
    });
  }

  /// Shows [title] and the rest. [artwork] goes along only when
  /// [artworkKey] changes; [commands] are the buttons to offer, from play,
  /// pause, toggle, skip (by [skip]), seek, next and previous.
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
    bool video = false,
  }) {
    if (!supported || _owner != owner) return;
    // Until its picture is loaded, the key is held back, or iOS would keep
    // no picture under it.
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
      'video': video,
    }).ignore();
  }

  /// iOS's sound for reading aloud, while [on]: it plays on with the phone
  /// locked, another app open or the ring switch on silent, and pauses what
  /// other apps play. Off, the sound is as it was before.
  static Future<void> spokenAudio(bool on) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('spokenAudio', on);
    } catch (_) {}
  }

  /// [manga]'s cover for the lock screen: the one set for it, else its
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

  static void release(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _artworkKey = null;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('clear').ignore();
  }
}
