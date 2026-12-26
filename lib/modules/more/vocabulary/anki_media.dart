import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/say_word.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';

/// The longer side of a card's picture: a phone's width, in a link's reach.
const _pictureSide = 640;

/// What a word's card carries besides its text, by the switches under Anki
/// cards; what can't be had is left out.
Future<AnkiMedia> ankiMedia(
  VocabularyWord w,
  BookReaderOptions o, {
  Future<Uint8List?> Function()? picture,
}) async {
  final sound = !o.ankiWordAudio
      ? null
      : await wordSound(
          w.word,
          w.lang,
          us: o.accent == 'us',
          entries: [WordLookup(w.word, w.lang, o).best.then((a) => a?.entry)],
        );
  Uint8List? seen;
  try {
    final bytes = o.ankiPicture ? await picture?.call() : null;
    if (bytes != null) seen = await compute(cardPicture, bytes);
  } catch (_) {
    // The card goes without it.
  }
  return (sound: sound, picture: seen);
}

/// [bytes] as a small JPEG; null when they are no picture.
@visibleForTesting
Uint8List? cardPicture(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null) return null;
  final wide = image.width >= image.height;
  final large = (wide ? image.width : image.height) > _pictureSide;
  return img.encodeJpg(
    large
        ? img.copyResize(
            image,
            width: wide ? _pictureSide : null,
            height: wide ? null : _pictureSide,
          )
        : image,
    quality: 70,
  );
}
