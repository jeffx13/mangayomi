import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/page_lookup.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/words/bubble_words.dart';
import 'package:mangayomi/modules/manga_reader/words/page_texts.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:shiori/shiori.dart';

/// A page view on screen, as words are found and drawn in it.
abstract interface class PageSpot {
  UChapDataPreload get page;

  /// Null while it has no size.
  PictureView? get view;

  /// The view's point under [global], null outside the view.
  Offset? toLocal(Offset global);

  Offset toGlobal(Offset local);

  /// The screen's part the pages are turned in, null outside a pager.
  Rect? get frame;

  /// Whether any of it can be seen: a neighbor kept ready is not read ahead.
  bool get onScreen;
}

/// A translation where a bubble's words stood, in the picture's pixels.
class TranslatedBubble {
  TranslatedBubble(this.room, this.ground, this.text);

  final Rect room;
  final Color ground;
  final String text;

  /// Laid out to fit [room], kept by whoever draws it.
  TextPainter? laidOut;
}

/// The word the card shows, and where it is marked.
typedef WordShown = ({BookLookup lookup, String page, List<Rect> marks});

/// The words in the pages' pictures: held, looked up and translated.
class PageWords extends ChangeNotifier {
  PageWords(this.at, {required this.menu, required this.onCard});

  final ReaderPosition at;

  /// Opens what holding a page offered before there were words.
  final void Function(UChapDataPreload page) menu;

  /// Told as the card opens and as it goes.
  final void Function(bool open) onCard;

  /// Kept over the chapters of one sitting.
  static bool translating = false;

  late final _texts = PageTexts(at.ref.read(readPictureProvider));
  final _spots = <PageSpot>{};

  WordShown? shown;

  /// Where the finger waits while a page is being read.
  final waiting = ValueNotifier<Offset?>(null);

  /// Whether the page under the finger is being read.
  bool get reading => waiting.value != null || (_sign?.isActive ?? false);

  /// How many pages are being translated.
  final busy = ValueNotifier(0);

  Offset _finger = Offset.zero;
  bool _secondary = false;
  int _asked = 0;
  Timer? _sign;
  bool _disposed = false;

  bool get _alive => !_disposed && at.context.mounted;

  void pointerDown(PointerDownEvent event) {
    _finger = event.position;
    _secondary = event.buttons == kSecondaryButton;
  }

  void register(PageSpot spot) => _spots.add(spot);
  void unregister(PageSpot spot) => _spots.remove(spot);

  String get _language {
    final lang = at.controller.getManga().lang ?? '';
    return const {'all', 'multi'}.contains(lang) ? '' : lang;
  }

  /// The file [page] is shown from, null while there is none.
  Future<PagePicture?> picture(UChapDataPreload page) async {
    final path = page.resolvedFilePath ?? await page.getLocalFilePath;
    if (path == null) return null;
    return (
      path: path,
      crop: at.ref.read(cropBordersStateProvider) && !page.animated,
      region: page.srcRect,
    );
  }

  Future<PictureReader> _reader() async {
    await at.ref.read(deviceReadsPicturesProvider.future);
    return at.ref.read(pictureReaderProvider);
  }

  /// The view under [global] and the pixel of its picture there.
  (PageSpot, PictureView, Offset)? under(Offset global) {
    for (final spot in _spots) {
      final view = spot.view, local = spot.toLocal(global);
      if (view == null || local == null || !view.drawn.contains(local)) {
        continue;
      }
      return (spot, view, view.toPicture(local));
    }
    return null;
  }

  PageSpot? spotOf(UChapDataPreload page) {
    for (final spot in _spots) {
      if (identical(spot.page, page)) return spot;
    }
    return null;
  }

  /// [pixels] of the screen around [global], in the picture's.
  double _reach(PageSpot spot, PictureView view, Offset global, double pixels) {
    final there = spot.toLocal(global + Offset(pixels, 0));
    final here = spot.toLocal(global);
    if (there == null || here == null) return pixels / view.scale;
    return (view.toPicture(there) - view.toPicture(here)).distance;
  }

  /// A page was held, or clicked with the other button.
  Future<void> hold(UChapDataPreload page) async {
    if (_secondary || !at.ref.read(learningProvider).holdBubble) {
      return menu(page);
    }
    await _read(page, _finger);
  }

  Future<void> _read(UChapDataPreload page, Offset finger) async {
    final found = under(finger);
    if (found == null) return menu(page);
    final (spot, view, point) = found;
    final asked = ++_asked;
    _sign?.cancel();
    // shiori: how long a read may take before it is worth a sign
    _sign = Timer(const Duration(milliseconds: 300), () {
      waiting.value = finger;
    });
    var by = PictureReader.google;
    List<PictureBubble>? bubbles;
    try {
      final file = await picture(spot.page);
      if (file != null) {
        by = await _reader();
        bubbles = await _texts.bubbles(
          file,
          by: by,
          language: _language,
          at: point,
        );
      }
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'reader_words');
      if (_alive && asked == _asked) {
        _sayUnread(error, by, () => unawaited(_read(page, finger)));
      }
      return;
    } finally {
      if (!_disposed && asked == _asked) {
        _sign?.cancel();
        waiting.value = null;
      }
    }
    if (!_alive || asked != _asked) return;
    final reach = _reach(spot, view, finger, 24);
    final opened = await _show(spot, view, bubbles ?? const [], point, reach);
    if (!opened && _alive && asked == _asked) menu(page);
  }

  void _sayUnread(Object error, PictureReader by, VoidCallback again) {
    final l10n = at.context.l10n;
    final name = by == PictureReader.google
        ? 'Google Lens'
        : l10n.learning_this_device(deviceWord(at.context));
    botToast(
      error is TimeoutException
          ? l10n.book_lookup_timeout(name)
          : l10n.reader_words_unread(name),
      tone: ShioriToastTone.error,
      actions: [ShioriToastAction(l10n.retry, again)],
    );
  }

  /// Marks the word at [point] and opens the card on it; false where there is
  /// none.
  Future<bool> _show(
    PageSpot spot,
    PictureView view,
    List<PictureBubble> bubbles,
    Offset point,
    double reach,
  ) async {
    final bubble = bubbleAt(bubbles, point, reach: reach);
    if (bubble == null) return false;
    final sentence = asWritten(bubble.text);
    final asked = _asked;
    final found = await wordIn(
      sentence,
      bubble.letterAt(point),
      segment: (text, place) => lookupChannel<String>('wordAt', {
        'text': text,
        'at': place,
      }).then<String?>((w) => w, onError: (Object _) => null),
    );
    final page = spot.page;
    if (found == null || !_alive || asked != _asked || page.chapter == null) {
      return false;
    }
    var word = sentence.substring(found.$1, found.$2);
    if (sentence != bubble.text && word != 'I') word = word.toLowerCase();
    final marks = bubble.boxesOf(found.$1, found.$2);
    final around = view.toView(marks.reduce((a, b) => a.expandToInclude(b)));
    final top = spot.toGlobal(around.topLeft).dy;
    final bottom = spot.toGlobal(around.bottomRight).dy;
    final opened = shown != null;
    final file = await picture(page);
    if (_disposed || !at.context.mounted || asked != _asked) return false;
    shown = (
      page: page.widgetKey,
      marks: marks,
      lookup: BookLookup(
        text: word,
        manga: at.controller.getManga(),
        chapter: page.chapter!,
        place: placeOfPage(page.index!),
        lang: _language,
        sentence: sentence,
        sentenceAt: found.$1,
        lower: (top + bottom) / 2 > MediaQuery.sizeOf(at.context).height / 2,
        top: top,
        bottom: bottom,
        picture: file == null ? null : () => _around(file, bubble.box),
      ),
    );
    notifyListeners();
    if (!opened) onCard(true);
    return true;
  }

  /// The bubble with what stands around it, for a card's picture.
  Future<Uint8List?> _around(PagePicture picture, Rect bubble) async {
    final whole =
        picture.region ??
        (Offset.zero & await pictureSize(picture.path, crop: picture.crop));
    final cut = Rect.fromLTRB(
      bubble.left - bubble.width,
      bubble.top - bubble.height,
      bubble.right + bubble.width,
      bubble.bottom + bubble.height,
    ).intersect(whole);
    return cutPicture(picture.path, cut, crop: picture.crop);
  }

  /// A tap beside the card: on another word of a bubble already read it moves
  /// there, else it closes.
  Future<void> tap(Offset global) async {
    if (under(global) case (final spot, final view, final point)) {
      final file = await picture(spot.page);
      if (file != null && _alive) {
        final bubbles = await _texts.known(file, await _reader());
        if (!_alive) return;
        _asked++;
        final reach = _reach(spot, view, global, 12);
        if (await _show(spot, view, bubbles, point, reach)) return;
      }
    }
    close();
  }

  void close() {
    _asked++;
    // A read still under way is given up, and its sign with it.
    _sign?.cancel();
    waiting.value = null;
    if (shown == null) return;
    shown = null;
    notifyListeners();
    onCard(false);
  }

  final _translated = <String, List<TranslatedBubble>>{};
  final _pending = <String>{};

  /// Pages that failed, asked for again only by hand.
  final _failed = <String>{};
  Future<void> _queue = Future.value();

  /// A failure is said once, until a page is translated again.
  bool _told = false;

  void toggleTranslate() {
    translating = !translating;
    _forgetFailed();
    notifyListeners();
    look();
  }

  /// Pages that failed are asked for again, those that came in part too.
  void _forgetFailed() {
    _told = false;
    _failed
      ..forEach(_translated.remove)
      ..clear();
  }

  String _key(UChapDataPreload page) =>
      '${page.widgetKey}|${at.ref.read(cropBordersStateProvider)}|'
      '${pageTranslator(at.ref)}';

  /// What to draw over [page].
  ({List<Rect> marks, List<TranslatedBubble> translated}) over(
    UChapDataPreload page,
  ) => (
    marks: shown?.page == page.widgetKey ? shown!.marks : const [],
    translated: translating && !_disposed
        ? _translated[_key(page)] ?? const []
        : const [],
  );

  /// Translates what can be seen of the views there are.
  void look() {
    if (!translating) return;
    for (final spot in [..._spots]) {
      seen(spot);
    }
  }

  /// A view may have come onto the screen.
  void seen(PageSpot spot) {
    if (!translating || !_alive || spot.page.isTransitionPage) return;
    if (!spot.onScreen) return;
    final page = spot.page;
    final key = _key(page);
    if (_translated.containsKey(key) || _failed.contains(key)) return;
    if (!_pending.add(key)) return;
    busy.value++;
    // One at a time: each holds a whole page's pixels.
    _queue = _queue.then((_) async {
      try {
        // Not one that has been scrolled past meanwhile.
        if (_alive &&
            translating &&
            _spots.any(
              (s) => s.page.widgetKey == page.widgetKey && s.onScreen,
            )) {
          await _translate(page, key);
        }
      } finally {
        _pending.remove(key);
        if (!_disposed) busy.value--;
      }
    });
  }

  Future<void> _translate(UChapDataPreload page, String key) async {
    var by = PictureReader.google;
    final List<PictureBubble> bubbles;
    final PagePicture? file;
    try {
      file = await picture(page);
      if (file == null || !_alive) return;
      by = await _reader();
      bubbles = await _texts.bubbles(file, by: by, language: _language);
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'reader_words');
      _failed.add(key);
      if (_alive && !_told) {
        _told = true;
        _sayUnread(error, by, _again);
      }
      return;
    }
    if (!_alive) return;
    final texts = [for (final b in bubbles) asWritten(b.text)];
    try {
      final result = texts.isEmpty
          ? null
          : await translatePageTexts(at.ref, texts, lang: _language);
      if (!_alive) return;
      final pixels = texts.isEmpty ? null : await picturePixels(file);
      if (!_alive) return;
      final translated = <TranslatedBubble>[];
      for (final (i, bubble) in bubbles.indexed) {
        final text = result?.done[texts[i]] ?? '';
        if (text.isEmpty) continue;
        final found = groundOf(
          pixels!.rgba,
          pixels.width,
          pixels.height,
          bubble.box.shift(-pixels.at),
        );
        translated.add(
          TranslatedBubble(found.room.shift(pixels.at), found.ground, text),
        );
      }
      if (result?.failure case final failure?) {
        // What did come shows.
        if (translated.isNotEmpty) _translated[key] = translated;
        _failed.add(key);
        _sayFailed(failure);
      } else {
        _translated[key] = translated;
        _told = false;
      }
      notifyListeners();
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'reader_translate');
      _failed.add(key);
      if (_alive) _sayFailed(failureOf('google', error));
    }
  }

  void _sayFailed(TranslateFailure failure) {
    if (_told) return;
    _told = true;
    final l10n = at.context.l10n;
    botToast(
      pageTranslationFailure(at.context, at.ref, failure, lang: _language),
      tone: ShioriToastTone.error,
      actions: [ShioriToastAction(l10n.retry, _again)],
    );
  }

  void _again() {
    if (!_alive) return;
    _forgetFailed();
    look();
  }

  /// [page] is fetched anew: what was read of its file no longer holds.
  void forget(UChapDataPreload page) {
    if (page.resolvedFilePath ?? page.localImagePath case final path?) {
      _texts.forget(path);
    }
    _translated.removeWhere((key, _) => key.startsWith('${page.widgetKey}|'));
    _failed.removeWhere((key) => key.startsWith('${page.widgetKey}|'));
  }

  @override
  void dispose() {
    _disposed = true;
    _sign?.cancel();
    waiting.dispose();
    busy.dispose();
    super.dispose();
  }
}
