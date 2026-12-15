import 'dart:async';
import 'dart:io';

import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/modules/novel/tts/azure_speech.dart';
import 'package:mangayomi/modules/novel/tts/azure_speech_engine.dart';
import 'package:mangayomi/modules/novel/tts/speech_engine.dart';
import 'package:mangayomi/services/secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The user's Azure Speech key and region, in the system's secure storage on
/// this device: never in options that backups carry.
class AzureSpeechSettings {
  const AzureSpeechSettings({this.key = '', this.region = ''});

  static const _keyName = 'tts_azure_key';
  static const _regionName = 'tts_azure_region';

  final String key;
  final String region;

  bool get isSet => key.isNotEmpty && region.isNotEmpty;

  static Future<AzureSpeechSettings> load() async {
    try {
      final key = await deviceOnlySecureStorage.read(key: _keyName);
      final region = await deviceOnlySecureStorage.read(key: _regionName);
      return AzureSpeechSettings(
        key: key?.trim() ?? '',
        region: region?.trim().toLowerCase() ?? '',
      );
    } catch (_) {
      return const AzureSpeechSettings();
    }
  }

  /// Stores them; false when the keychain refused.
  static Future<bool> save(AzureSpeechSettings s) async {
    try {
      await clear();
      await deviceOnlySecureStorage.write(key: _keyName, value: s.key.trim());
      await deviceOnlySecureStorage.write(
        key: _regionName,
        value: s.region.trim().toLowerCase(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> clear() async {
    try {
      await deviceOnlySecureStorage.delete(key: _keyName);
      await deviceOnlySecureStorage.delete(key: _regionName);
    } catch (_) {}
  }

  AzureSpeechClient client(AzureUsage? usage) =>
      AzureSpeechClient(key: key, region: region, usage: usage);
}

AzureUsage? _usage;

/// The month's character count, kept in the application support directory.
Future<AzureUsage> azureUsage() async {
  if (_usage != null) return _usage!;
  final dir = await getApplicationSupportDirectory();
  return _usage = AzureUsage(File(p.join(dir.path, 'azure_speech_usage.json')));
}

/// Plays the engine's audio with media_kit. mpv is told to leave the iOS
/// audio session alone, so the spoken-audio session read aloud sets (and the
/// lock screen) stays as it is.
class MediaKitAzurePlayer implements AzureAudioPlayer {
  MediaKitAzurePlayer()
    : _player = Player(
        configuration: const PlayerConfiguration(
          iosManageAudioSession: false,
          options: {'audio-pitch-correction': 'yes'},
        ),
      ) {
    _player.stream.completed.listen((done) {
      if (done && _opened) _end(true);
    });
    _player.stream.error.listen((e) {
      if (_done != null && !_done!.isCompleted) {
        _done!.completeError(SpeechEngineError('Could not play the audio: $e'));
      }
    });
    _player.stream.position.listen((d) {
      if (_opened) _position.add(d);
    });
  }

  final Player _player;
  final _position = StreamController<Duration>.broadcast();
  Completer<bool>? _done;
  bool _opened = false;

  @override
  Stream<Duration> get position => _position.stream;

  void _end(bool completed) {
    _opened = false;
    if (_done != null && !_done!.isCompleted) _done!.complete(completed);
  }

  @override
  Future<bool> play(
    String path, {
    required double rate,
    Duration from = Duration.zero,
    bool paused = false,
  }) async {
    _end(false);
    final done = _done = Completer<bool>();
    try {
      await _player.setRate(rate);
      await _player.open(Media(path, start: from), play: !paused);
    } catch (e) {
      throw SpeechEngineError('Could not play the audio: $e');
    }
    if (!done.isCompleted) _opened = true;
    return done.future;
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() async {
    _end(false);
    await _player.stop();
  }

  @override
  Future<void> dispose() async {
    _end(false);
    await _position.close();
    await _player.dispose();
  }
}

/// The engine for [s], keeping audio in the application cache directory.
Future<AzureSpeechEngine> createAzureSpeechEngine(AzureSpeechSettings s) async {
  final cache = await getApplicationCacheDirectory();
  final client = s.client(await azureUsage());
  return AzureSpeechEngine(
    synthesize: client.synthesize,
    player: MediaKitAzurePlayer(),
    cacheDir: Directory(p.join(cache.path, 'azure_speech')),
  );
}
