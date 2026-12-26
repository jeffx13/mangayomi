import 'dart:async';
import 'dart:ffi';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as generated;
import 'package:media_kit/media_kit.dart';

/// What takes the pictures of one video.
abstract interface class ScrubCamera {
  /// The picture at or just before [at], as a JPEG.
  Future<Uint8List?> shot(Duration at);
  Future<void> close();
}

/// Frames at the places a seek bar is dragged to. The camera is made for the
/// first drag and closed a while after the last.
class ScrubPreview {
  ScrubPreview(this.source, {this.camera = MpvScrubCamera.new});

  /// The video to take them from, with its width by its height, or null for
  /// none.
  final (Media, double)? Function() source;
  final ScrubCamera Function(Media media, double aspect) camera;

  /// The last picture taken in the drag under way; null until there is one.
  final picture = ValueNotifier<Uint8List?>(null);

  static const _linger = Duration(seconds: 5);
  static const _between = Duration(milliseconds: 250);

  /// A tap on the bar is over sooner than this, and makes no camera.
  static const _tap = Duration(milliseconds: 150);

  (String, ScrubCamera)? _camera;
  Duration? _wanted;
  Timer? _idle;
  Timer? _held;
  bool _taking = false;
  bool _dragging = false;
  bool _disposed = false;

  /// The finger is at [at].
  void show(Duration at) {
    if (_disposed) return;
    _wanted = at;
    _idle?.cancel();
    if (!_dragging) {
      _dragging = true;
      _held = Timer(_tap, () {
        if (!_taking) unawaited(_take());
      });
    } else if (!_taking && !(_held?.isActive ?? false)) {
      unawaited(_take());
    }
  }

  /// The finger is up.
  void end() {
    if (!_dragging || _disposed) return;
    _dragging = false;
    _held?.cancel();
    _wanted = null;
    picture.value = null;
    _idle?.cancel();
    _idle = Timer(_linger, close);
  }

  /// Lets the camera go at once, as for another video.
  void close() {
    _idle?.cancel();
    _wanted = null;
    final open = _camera;
    _camera = null;
    if (open != null) unawaited(open.$2.close().catchError((_) {}));
  }

  void dispose() {
    _held?.cancel();
    close();
    _disposed = true;
    picture.dispose();
  }

  Future<void> _take() async {
    _taking = true;
    while (_wanted != null && !_disposed) {
      final at = _wanted!;
      _wanted = null;
      final video = source();
      if (video == null) break;
      final (media, aspect) = video;
      final pause = Future<void>.delayed(_between);
      if (_camera?.$1 != media.uri) {
        close();
        _camera = (media.uri, camera(media, aspect));
      }
      final open = _camera!.$2;
      Uint8List? taken;
      try {
        taken = await open.shot(at);
      } catch (_) {
        // No picture is no loss: the time stands alone.
      }
      if (_disposed) break;
      if (taken != null && _dragging && _camera?.$2 == open) {
        picture.value = taken;
      }
      await pause;
    }
    _taking = false;
  }
}

/// A second, silent player decoding small in software, so the one playing
/// keeps the hardware decoder.
class MpvScrubCamera implements ScrubCamera {
  MpvScrubCamera(this.media, this.aspect) {
    _opened = _open();
  }

  final Media media;
  final double aspect;
  late final Future<void> _opened;
  late final Player _player = Player(
    configuration: PlayerConfiguration(
      autoLoadScripts: false,
      bufferSize: 4 * 1024 * 1024,
      iosManageAudioSession: false,
      options: {
        'vid': 'auto',
        'aid': 'no',
        'sid': 'no',
        'sub-auto': 'no',
        'audio-file-auto': 'no',
        'hwdec': 'no',
        'hls-bitrate': 'min',
        // Not vd-lavc-skipframe: the decoder then reads on for further key
        // frames, to the end of the file.
        'vd-lavc-skiploopfilter': 'all',
        'vd-lavc-threads': '2',
        'vf': smallPicture(aspect),
      },
      eventHandler: (event) async {
        if (event.ref.event_id ==
            generated.mpv_event_id.MPV_EVENT_PLAYBACK_RESTART) {
          if (_frame case final frame? when !frame.isCompleted) {
            frame.complete();
          }
        }
      },
    ),
  );

  /// mpv's own filter for a picture 320 px along its longer side: the libmpv
  /// of the phones and the Mac comes without FFmpeg's `scale`.
  @visibleForTesting
  static String smallPicture(double aspect) {
    int side(double share) => max(1, (160 * min(1, share)).round()) * 2;
    final (w, h) = (side(aspect), side(1 / aspect));
    return 'format=w=$w:h=$h:dw=$w:dh=$h:convert=yes';
  }

  /// Completed once mpv has the frame it was last asked for.
  Completer<void>? _frame;

  Future<void> _expect(Future<void> Function() ask) async {
    final frame = _frame = Completer<void>();
    await ask();
    await frame.future.timeout(const Duration(seconds: 8));
  }

  Future<void> _open() async {
    final platform = _player.platform as NativePlayer;
    // Set once mpv is up: media_kit writes its own over the options above.
    for (final (name, value) in const [
      ('ao', 'null'),
      ('hr-seek', 'no'),
      // Nothing read ahead, and nothing of it written to disk.
      ('cache', 'no'),
      ('cache-on-disk', 'no'),
      ('demuxer-readahead-secs', '0'),
    ]) {
      await platform.setProperty(name, value);
    }
    await _expect(() => _player.open(media, play: false));
  }

  @override
  Future<Uint8List?> shot(Duration at) async {
    await _opened;
    await _expect(() => _player.seek(at));
    return _player.screenshot(format: 'image/jpeg');
  }

  @override
  Future<void> close() async {
    try {
      await _opened;
    } catch (_) {}
    await _player.dispose();
  }
}
