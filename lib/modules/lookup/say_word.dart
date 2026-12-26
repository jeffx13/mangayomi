import 'dart:async';
import 'dart:typed_data';

import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:material_ui/material_ui.dart';

/// By the recording of the first of [entries] that has one, else in the
/// system's voice; nothing once [wanted] is false.
Future<void> sayWord(
  String word,
  String language, {
  required bool us,
  required List<Future<WordEntry?>> entries,
  required bool Function() wanted,
}) async {
  final url = await _recording(entries, us: us);
  // Closed, or on to another word, before the entry came.
  if (!wanted()) return;
  final recording = url;
  // Read aloud, started again by the headphones, waits for this too.
  final voice = NovelTtsService.instance..wait();
  await voice.speakWord(
    word,
    language,
    recording: recording == null
        ? null
        : () async => await lookupChannel<bool>('play', recording) == true,
  );
}

/// The recording of the first of [entries] that has one.
Future<String?> _recording(
  List<Future<WordEntry?>> entries, {
  required bool us,
}) async {
  String? url;
  for (final entry in entries) {
    url ??= (await entry.timeout(
      const Duration(seconds: 3),
      onTimeout: () => null,
    ))?.audio(us: us);
  }
  return url;
}

/// A word's sound as a file.
typedef WordSound = ({Uint8List bytes, String ext});

/// What [sayWord] would say, as a file for a card; null where it can't be had.
Future<WordSound?> wordSound(
  String word,
  String language, {
  required bool us,
  required List<Future<WordEntry?>> entries,
}) async {
  try {
    if (await _recording(entries, us: us) case final url?) {
      final uri = Uri.parse(url);
      final response = await lookupClient
          .get(uri, headers: {'User-Agent': lookupUserAgent})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        final ext = uri.path.split('.').last.toLowerCase();
        return (
          bytes: response.bodyBytes,
          ext: const {'ogg', 'wav'}.contains(ext) ? ext : 'mp3',
        );
      }
    }
  } catch (_) {
    // The system's voice stands in.
  }
  try {
    return await NovelTtsService.instance.wordFile(word, language);
  } catch (_) {
    return null;
  }
}

/// For passages and answers; its value is what it is saying.
class CardVoice extends ValueNotifier<String?> {
  CardVoice() : super(null);

  bool _gone = false;

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }

  /// Ends it instead while it is being said.
  Future<void> say(String text, String language) async {
    final voice = NovelTtsService.instance;
    if (value == text) return voice.endWord();
    voice.wait();
    value = text;
    try {
      await voice.speakWord(text, language);
    } finally {
      if (!_gone && value == text) value = null;
    }
  }

  void hush() {
    if (value != null) unawaited(NovelTtsService.instance.endWord());
  }
}
