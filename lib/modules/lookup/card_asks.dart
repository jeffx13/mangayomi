// Ask AI of one card: the conversations of its lookups, who can answer them and
// in which language.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_models.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/lookup_session.dart';
import 'package:mangayomi/modules/lookup/model_ratings_file.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:material_ui/material_ui.dart';

class CardAsks extends ChangeNotifier {
  CardAsks(this._ref, this._session, {required this.appLocale});

  final WidgetRef _ref;
  final LookupSession _session;

  final Locale Function() appLocale;

  /// By word, so that coming back to one asks nothing again.
  final _asks = <String, AskConversation>{};

  /// Empty until known.
  String device = '';

  bool _gone = false;

  bool get closed => _gone;

  BookReaderOptions get _o => _ref.read(bookReaderOptionsProvider);

  void _set(void Function(BookReaderOptions o) change) =>
      _ref.read(bookReaderOptionsProvider.notifier).set(change);

  @override
  void dispose() {
    _gone = true;
    close();
    super.dispose();
  }

  /// For another lookup of the page.
  void close() {
    for (final c in _asks.values) {
      c.dispose();
    }
    _asks.clear();
  }

  String get key =>
      '${_session.subject.term}\u0000${_session.subject.sentence}';

  /// Null until [open]ed.
  AskConversation? get current => _asks[key];

  /// Asks what the word means here as it starts, unless the reader likes to ask
  /// first.
  void open() {
    unawaited(
      deviceModelState().then((state) {
        if (_gone || state == device) return;
        device = state;
        notifyListeners();
      }),
    );
    if (current case final ask?) {
      // One that waits out a limit asks by itself.
      if (!ask.waiting) askFailed();
      return;
    }
    final (s, l, o) = (_session.subject, _session.lookup, _o);
    final subject = AskSubject(
      // A word tapped in the card goes without the book's text around it.
      selection: s.text,
      sentence: s.sentence,
      at: s.sentenceAt,
      paragraph: s.sentence.isEmpty && !(s.fromBook && s.term == l.term)
          ? ''
          : l.paragraph,
      title: l.book.title,
      author: l.author,
    );
    final ask = _asks[key] = AskConversation(
      subject,
      turns: keptTurns(_keptAs(subject)),
      route: _route,
      device: askDeviceModel,
      tell: _tell,
      learn: _learn,
    );
    if (ask.turns.isEmpty && o.askAtOnce) ask.ask(AskKind.meaning);
  }

  /// Another language or length has answers of its own.
  String _keptAs(AskSubject subject) =>
      '${subject.context} $language ${_o.askLong}';

  /// Of whoever answers now; all is kept under that from here on.
  void askAnew() {
    if (current case final ask?) {
      keepTurns(_keptAs(ask.subject), ask.turns);
      ask.askAnew();
    }
  }

  void askFailed() {
    if (current case final ask?
        when !ask.running && (ask.turns.lastOrNull?.answer.isEmpty ?? false)) {
      ask.retry();
    }
  }

  Future<AskRoute> _route() async {
    await LookupKeys.load();
    // For what a model is known to take; the question doesn't wait for it.
    unawaited(loadModelRatings());
    final device = await deviceModelState();
    final o = _o;
    return AskRoute(
      online: askServiceId(o) == deviceService ? null : askConfig(o),
      device: device,
      language: language,
      long: o.askLong,
      standIn: o.askDeviceStandIn,
    );
  }

  /// Empty for nobody, or not known yet.
  String get service => switch (askServiceId(_o)) {
    '' => device == 'available' ? deviceService : '',
    final id => id,
  };

  /// All that changes an answer, to compare before and after Settings.
  Object get answerer {
    final o = _o;
    final c = askConfig(o);
    return (service, c?.url, c?.model, c?.key, language, o.askLong);
  }

  bool _tell(String id) {
    if (_o.askTold.contains(id)) return false;
    _set((o) => o.askTold = [...o.askTold, id]);
    return true;
  }

  void _learn(AiConfig asked, AiFailure? failure, Duration? took) {
    if (tried(_o.askTried, asked, failure, took: took) case final now?) {
      _set((o) => o.askTried = now);
    }
  }

  String get appLanguage => languageCodeOf(appLocale());

  /// Null where it is the app's.
  String? get languageOfBook {
    final tag = _session.lookup.lang;
    final book = bookLanguage(tag);
    if (book.isEmpty || book == baseLanguage(appLanguage)) return null;
    if (book != 'zh') return book;
    return isTraditionalChinese(tag) ? 'zh-Hant' : 'zh-Hans';
  }

  bool get answersInBook =>
      languageOfBook != null &&
      (_o.askInBookFor[bookLanguage(_session.lookup.lang)] ?? _o.askInBook);

  String get language => answersInBook ? languageOfBook! : appLanguage;

  /// Also asks the last question again.
  void answerInBook(bool inBook) {
    if (inBook == answersInBook) return;
    final book = bookLanguage(_session.lookup.lang);
    _set((o) => o.askInBookFor = {...o.askInBookFor, book: inBook});
    notifyListeners();
    askAnew();
  }
}
