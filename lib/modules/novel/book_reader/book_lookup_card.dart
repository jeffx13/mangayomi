import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shiori/shiori.dart';

/// Apple's dictionary, readings and translation, on iOS (`AppDelegate.swift`).
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

Future<T?> lookupChannel<T>(String method, [Object? args]) async {
  if (!Platform.isIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

enum LookupSide { meaning, translation }

/// What the page asked to look up, and where it was selected.
class BookLookup {
  BookLookup.fromPage(
    Map<String, dynamic> m, {
    required Manga manga,
    required Chapter row,
    required this.side,
  }) : text = '${m['text'] ?? ''}',
       lang = '${m['lang'] ?? ''}',
       sentence = '${m['context'] ?? ''}',
       lower = m['lower'] == true,
       book = (
         title: manga.name ?? '',
         source: manga.source,
         link: manga.link,
         chapterUrl: row.url,
         cfi: m['cfi'] as String?,
       );

  final String text;

  /// The book's language tag.
  final String lang;
  final String sentence;

  /// The selection is in the lower half of the screen: the card goes on top.
  final bool lower;

  /// The side asked for; null keeps the card's.
  final LookupSide? side;

  /// Where a saved word comes from.
  final ({
    String title,
    String? source,
    String? link,
    String? chapterUrl,
    String? cfi,
  })
  book;

  /// The selection without the punctuation around it.
  String get term => text.trim().replaceAll(
    RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true),
    '',
  );
}

/// Define with iOS Dictionary chosen first: Apple's dictionary instead of the
/// card, when it has the word. True when it opened.
Future<bool> appleDictionaryFirst(WidgetRef ref, BookLookup lookup) async {
  if (!Platform.isIOS ||
      ref.read(bookReaderOptionsProvider).dictionary != 'apple') {
    return false;
  }
  if (await lookupChannel<bool>('hasDefinition', lookup.term) != true) {
    return false;
  }
  await lookupChannel<void>('showDefinition', lookup.term);
  return true;
}

// ---------------------------------------------------------------------------
// Languages
// ---------------------------------------------------------------------------

/// Languages to translate into, by their own names: Apple's on iOS, which
/// it lists itself; elsewhere what Google takes. English, Chinese, Japanese
/// and Korean lead.
const translateLanguages = {
  'en': 'English',
  'zh-Hans': '简体中文',
  'zh-Hant': '繁體中文',
  'ja': '日本語',
  'ko': '한국어',
  'ar': 'العربية',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'pt': 'Português',
  'ru': 'Русский',
  'th': 'ไทย',
  'tr': 'Türkçe',
  'uk': 'Українська',
  'vi': 'Tiếng Việt',
};

const _leading = ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko'];

/// The device's language, as [translateLanguages] names it.
String deviceLanguage() {
  final l = WidgetsBinding.instance.platformDispatcher.locale;
  if (l.languageCode != 'zh') return l.languageCode;
  final traditional =
      l.scriptCode == 'Hant' ||
      const {'TW', 'HK', 'MO'}.contains(l.countryCode);
  return traditional ? 'zh-Hant' : 'zh-Hans';
}

/// The language translations go into: the one chosen, else the device's.
String translateTarget(BookReaderOptions o) => switch (o.translateTo) {
  '' => deviceLanguage(),
  'zh' => 'zh-Hans', // as 0.9.108 kept it
  final code => code,
};

String languageName(String code) {
  final base = baseLanguage(code);
  return translateLanguages[code] ??
      translateLanguages[base] ??
      (base == 'zh' ? translateLanguages['zh-Hans']! : code);
}

/// Chooses the language to translate into: those on this iPhone first, then
/// the recent ones, then all, with a search.
Future<void> pickTranslateLanguage(
  BuildContext context,
  WidgetRef ref, {
  String source = '',
}) async {
  final o = ref.read(bookReaderOptionsProvider);
  final code = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    builder: (_) => _LanguageSheet(
      current: translateTarget(o),
      recent: o.recentTranslateTo,
      languages: lookupChannel<List<Object?>>('languages', source),
    ),
  );
  if (code == null) return;
  ref
      .read(bookReaderOptionsProvider.notifier)
      .set(
        (x) => x
          ..translateTo = code
          ..recentTranslateTo = [
            code,
            ...x.recentTranslateTo.where((c) => c != code),
          ].take(4).toList(),
      );
}

typedef _Language = ({String code, String name, bool installed});

class _LanguageSheet extends StatefulWidget {
  const _LanguageSheet({
    required this.current,
    required this.recent,
    required this.languages,
  });
  final String current;
  final List<String> recent;

  /// Apple's, on iOS: `{code, name, installed}` each.
  final Future<List<Object?>?> languages;

  @override
  State<_LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends State<_LanguageSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<List<Object?>?>(
      future: widget.languages,
      builder: (context, apple) {
        final all = <_Language>[
          if (apple.data case final list?)
            for (final m in list.whereType<Map>())
              (
                code: '${m['code']}',
                name: '${m['name']}',
                installed: m['installed'] == true,
              )
          else
            for (final e in translateLanguages.entries)
              (code: e.key, name: e.value, installed: false),
        ];
        int rank(_Language l) {
          final i = _leading.indexOf(l.code);
          return i < 0 ? _leading.length : i;
        }

        all.sort(
          (a, b) => rank(a) != rank(b)
              ? rank(a).compareTo(rank(b))
              : a.name.compareTo(b.name),
        );
        final query = _query.trim().toLowerCase();
        Widget tile(_Language l) => ListTile(
          dense: true,
          title: Text(l.name),
          trailing: l.code == widget.current
              ? Icon(Icons.check, color: scheme.primary)
              : null,
          onTap: () => Navigator.pop(context, l.code),
        );
        Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            text,
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
        final installed = all.where((l) => l.installed).toList();
        final recent = [
          for (final c in widget.recent)
            ?all.where((l) => l.code == c && !l.installed).firstOrNull,
        ];
        // what the search finds stays above the keyboard
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.book_lookup_search_languages,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView(
                  children: query.isNotEmpty
                      ? [
                          for (final l in all)
                            if (l.name.toLowerCase().contains(query) ||
                                l.code.toLowerCase().startsWith(query))
                              tile(l),
                        ]
                      : [
                          if (installed.isNotEmpty) ...[
                            heading(l10n.book_lookup_on_device),
                            ...installed.map(tile),
                          ],
                          if (recent.isNotEmpty) ...[
                            heading(l10n.book_lookup_recent),
                            ...recent.map(tile),
                          ],
                          heading(l10n.book_lookup_all),
                          ...all.map(tile),
                        ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Define opens Wiktionary or Apple's dictionary first, and where
/// translations go: in the Aa panel and in Settings.
class LookupSettings extends ConsumerWidget {
  const LookupSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Platform.isIOS)
          ListTile(
            dense: true,
            title: Text(l10n.book_define_opens),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  const ButtonSegment(
                    value: 'wiktionary',
                    label: Text('Wiktionary'),
                  ),
                  ButtonSegment(
                    value: 'apple',
                    label: Text(l10n.book_ios_dictionary),
                  ),
                ],
                selected: {o.dictionary},
                onSelectionChanged: (s) => ref
                    .read(bookReaderOptionsProvider.notifier)
                    .set((x) => x.dictionary = s.first),
              ),
            ),
          ),
        ListTile(
          dense: true,
          title: Text(l10n.book_translate_into),
          trailing: Text(
            o.translateTo.isEmpty
                ? '${l10n.book_device_language} · ${languageName(deviceLanguage())}'
                : languageName(translateTarget(o)),
          ),
          onTap: () => pickTranslateLanguage(context, ref),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// The card
// ---------------------------------------------------------------------------

/// The lookup card: docked at the bottom, or the top when the selection is
/// below the middle, over a page that stays live. Swipe it away or tap the
/// X; drag it up for more. Meaning and translation are its two sides;
/// swiping across moves between the word's entries.
class BookLookupCard extends ConsumerStatefulWidget {
  const BookLookupCard({
    super.key,
    required this.lookup,
    required this.colors,
    required this.onClose,
  });

  final BookLookup lookup;
  final BookTheme colors;
  final VoidCallback onClose;

  @override
  ConsumerState<BookLookupCard> createState() => _BookLookupCardState();
}

class _BookLookupCardState extends ConsumerState<BookLookupCard> {
  late LookupSide _side = widget.lookup.side ?? LookupSide.meaning;
  late String _term;
  Future<Definitions>? _definitions;
  Future<Map<Object?, Object?>?>? _translation;
  Future<String?> _reading = Future.value();
  Future<bool?> _apple = Future.value();
  VocabularyWord? _saved;
  final _pages = PageController();
  int _page = 0;
  double? _height;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _start(widget.lookup.term);
  }

  @override
  void didUpdateWidget(BookLookupCard old) {
    super.didUpdateWidget(old);
    if (widget.lookup.side case final side?) _side = side;
    if (widget.lookup.text != old.lookup.text) {
      _start(widget.lookup.term);
      _translation = null;
      _source = null;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _start(String term) {
    final lang = widget.lookup.lang;
    _term = term;
    _definitions = null;
    _reading = lookupChannel<String>('readings', {'text': term, 'lang': lang});
    _apple = lookupChannel<bool>('hasDefinition', term);
    _saved = vocabularyRepository.find(term, widget.lookup.sentence);
    _page = 0;
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  Future<Definitions> _define() => _definitions ??=
      define(_term, widget.lookup.lang).catchError((Object e) async {
        // offline: Apple's dictionary needs no connection
        if (e is! HttpException &&
            _side == LookupSide.meaning &&
            await _apple == true &&
            mounted) {
          unawaited(lookupChannel<void>('showDefinition', _term));
          widget.onClose();
        }
        throw e;
      });

  /// The language the translation found the text in.
  String? _source;

  Future<Map<Object?, Object?>?> _translate() => _translation ??=
      lookupChannel<Map<Object?, Object?>>('translate', {
        'text': widget.lookup.text,
        'lang': widget.lookup.lang,
        'target': translateTarget(ref.read(bookReaderOptionsProvider)),
      }).then((r) {
        _source = r?['source'] as String?;
        return r;
      });

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  /// The save or removal under way: a second tap joins it.
  Future<void>? _saving;

  Future<void> _toggleSave() =>
      _saving ??= _saveOrRemove().whenComplete(() => _saving = null);

  Future<void> _saveOrRemove() async {
    final l10n = context.l10n;
    final saved = _saved;
    if (saved != null) {
      await vocabularyRepository.delete([saved]);
      if (mounted) setState(() => _saved = null);
      botToast(l10n.book_lookup_removed, second: 2);
      return;
    }
    // taken now: another word may be looked up while these wait
    final (term, l, definitions, translation, reading) = (
      _term,
      widget.lookup,
      _define(),
      _translation,
      _reading,
    );
    final defs = await definitions
        .timeout(const Duration(seconds: 8))
        .then<Definitions?>((d) => d, onError: (Object _) => null);
    final translated = translation == null
        ? null
        : (await translation)?['text'] as String?;
    final word = VocabularyWord(
      word: term,
      base: defs?.forms.firstOrNull?.base,
      lang: l.lang,
      reading: await reading,
      meaning: [
        if (defs != null)
          for (final s in defs.senses.take(3))
            '${s.part}: ${s.meanings.take(2).join('; ')}',
        ?translated,
      ].join('\n'),
      sentence: l.sentence,
      bookTitle: l.book.title,
      source: l.book.source,
      link: l.book.link,
      chapterUrl: l.book.chapterUrl,
      cfi: l.book.cfi,
    );
    await vocabularyRepository.save(word);
    if (mounted && _term == term) setState(() => _saved = word);
    botToast(l10n.book_lookup_saved, second: 2);
  }

  void _speak() =>
      unawaited(NovelTtsService.instance.speakWord(_term, widget.lookup.lang));

  void _onDragUpdate(DragUpdateDetails d, bool top, double height) =>
      setState(() {
        _dragging = true;
        _height = (_height ?? height) + (top ? d.delta.dy : -d.delta.dy);
      });

  void _onDragEnd(DragEndDetails d, bool top, double height, double max) {
    // toward the edge it is docked at: away
    final v = top
        ? -d.velocity.pixelsPerSecond.dy
        : d.velocity.pixelsPerSecond.dy;
    if (v > 700 || (_height ?? height) < 120) return widget.onClose();
    setState(() {
      _dragging = false;
      _height = (v < -700 ? max : (_height ?? height)).clamp(200.0, max);
    });
  }

  // -------------------------------------------------------------------------
  // Drawing
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final base = Theme.of(context);
    final brightness = c.dark ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.link,
          brightness: brightness,
        ).copyWith(
          surface: Color.lerp(c.bg, c.fg, c.dark ? 0.1 : 0.05),
          onSurface: c.fg,
          onSurfaceVariant: c.fg.withValues(alpha: 0.7),
          primary: c.link,
        );
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final top = widget.lookup.lower;
    final max = size.height * 0.85;
    final height = (_height ?? (size.height * 0.36).clamp(220.0, max)).clamp(
      120.0,
      max,
    );
    final edge = top ? pad.top : pad.bottom;
    final radius = const Radius.circular(20);
    return Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Theme(
            data: base.copyWith(
              colorScheme: scheme,
              textTheme: base.textTheme.apply(
                bodyColor: c.fg,
                displayColor: c.fg,
              ),
              iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: ShioriMotion.of(context, ShioriMotion.standard),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => FractionalTranslation(
                translation: Offset(0, top ? -t : t),
                child: child,
              ),
              child: GestureDetector(
                onVerticalDragUpdate: (d) => _onDragUpdate(d, top, height),
                onVerticalDragEnd: (d) => _onDragEnd(d, top, height, max),
                child: AnimatedContainer(
                  duration: _dragging
                      ? Duration.zero
                      : ShioriMotion.of(context, ShioriMotion.standard),
                  curve: Curves.easeOutCubic,
                  height: height + edge,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: top
                        ? BorderRadius.vertical(bottom: radius)
                        : BorderRadius.vertical(top: radius),
                    boxShadow: const [
                      BoxShadow(blurRadius: 16, color: ShioriScrim.shadow),
                    ],
                  ),
                  padding: EdgeInsets.only(
                    top: top ? pad.top : 0,
                    bottom: top ? 0 : pad.bottom,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        if (!top) _grabber(scheme),
                        _header(context),
                        Expanded(
                          child: _side == LookupSide.meaning
                              ? _meaning(context)
                              : _translationSide(context),
                        ),
                        if (top) _grabber(scheme),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grabber(ColorScheme scheme) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(ShioriShape.pill),
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tts = NovelTtsService.instance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _term,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                FutureBuilder<String?>(
                  future: _reading,
                  builder: (context, r) => r.data?.isNotEmpty == true
                      ? Text(r.data!, style: TextStyle(color: scheme.primary))
                      : const SizedBox.shrink(),
                ),
                FutureBuilder<Definitions>(
                  future: _side == LookupSide.meaning ? _define() : null,
                  builder: (context, r) => r.data?.forms.isNotEmpty == true
                      ? Text(
                          r.data!.forms.map((f) => f.note).join('; '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (tts.isSupported)
            IconButton(
              tooltip: l10n.book_lookup_speak,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: tts.state == TtsState.stopped ? _speak : null,
            ),
          IconButton(
            tooltip: _saved == null
                ? l10n.book_lookup_save
                : l10n.book_lookup_saved,
            visualDensity: VisualDensity.compact,
            isSelected: _saved != null,
            icon: const Icon(Icons.bookmark_add_outlined),
            selectedIcon: Icon(Icons.bookmark_added, color: scheme.primary),
            onPressed: _toggleSave,
          ),
          _sideToggle(scheme),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close),
            onPressed: widget.onClose,
          ),
        ],
      ),
    );
  }

  /// The tiny switch between the two sides.
  Widget _sideToggle(ColorScheme scheme) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ShioriShape.pill),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (side, icon, tip) in [
              (
                LookupSide.meaning,
                Icons.menu_book_outlined,
                l10n.book_lookup_meaning,
              ),
              (LookupSide.translation, Icons.translate, l10n.book_translate),
            ])
              Tooltip(
                message: tip,
                child: InkWell(
                  borderRadius: BorderRadius.circular(ShioriShape.pill),
                  onTap: () => setState(() => _side = side),
                  child: AnimatedContainer(
                    duration: ShioriMotion.of(context, ShioriMotion.fast),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: side == _side ? scheme.primaryContainer : null,
                      borderRadius: BorderRadius.circular(ShioriShape.pill),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: side == _side
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _spinner() => const Center(
    child: SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    ),
  );

  Widget _meaning(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<Definitions>(
      future: _define(),
      builder: (context, r) {
        if (r.connectionState != ConnectionState.done) return _spinner();
        if (r.hasError) {
          return _message(
            l10n.book_lookup_failed,
            action: TextButton(
              onPressed: () => setState(() => _definitions = null),
              child: Text(l10n.retry),
            ),
          );
        }
        final senses = r.data!.senses;
        if (senses.isEmpty) return _noEntry(context);
        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: senses.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _sense(context, senses[i]),
              ),
            ),
            _meaningFooter(context, senses.length),
          ],
        );
      },
    );
  }

  Widget _sense(BuildContext context, Sense s) {
    final scheme = Theme.of(context).colorScheme;
    final book = baseLanguage(widget.lookup.lang);
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      children: [
        Text(
          [
            if (s.word != _term) s.word,
            s.part,
            if (s.lang != book) s.language,
          ].where((x) => x.isNotEmpty).join(' · '),
          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        for (final (i, m) in s.meanings.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(s.meanings.length == 1 ? m : '${i + 1}. $m'),
          ),
      ],
    );
  }

  Widget _meaningFooter(BuildContext context, int pages) {
    final scheme = Theme.of(context).colorScheme;
    final small = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: pages > 6
                ? Text(
                    '${_page + 1} / $pages',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  )
                : Row(
                    children: [
                      if (pages > 1)
                        for (var i = 0; i < pages; i++)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == _page
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                          ),
                    ],
                  ),
          ),
          _appleButton(context, style: small),
          TextButton(
            style: small,
            onPressed: () => launchUrl(
              Uri.https(
                'en.wiktionary.org',
                '/wiki/${Uri.encodeComponent(_term)}',
              ),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Wiktionary'),
          ),
        ],
      ),
    );
  }

  Widget _appleButton(BuildContext context, {ButtonStyle? style}) =>
      FutureBuilder<bool?>(
        future: _apple,
        builder: (context, has) => has.data == true
            ? TextButton.icon(
                style: style,
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(context.l10n.book_ios_dictionary),
                onPressed: () => lookupChannel<void>('showDefinition', _term),
              )
            : const SizedBox.shrink(),
      );

  Widget _noEntry(BuildContext context) {
    final l10n = context.l10n;
    final parts = partsToLookUp(_term);
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      children: [
        Text(l10n.book_lookup_no_entry(_term)),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.book_lookup_try_part),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final p in parts)
                ActionChip(
                  label: Text(p),
                  onPressed: () => setState(() => _start(p)),
                ),
            ],
          ),
        ],
        Align(alignment: Alignment.centerLeft, child: _appleButton(context)),
      ],
    );
  }

  Widget _message(String text, {Widget? action}) => ListView(
    primary: false,
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
    children: [
      Text(text),
      if (action != null) Align(alignment: Alignment.centerLeft, child: action),
    ],
  );

  Widget _translationSide(BuildContext context) {
    final l10n = context.l10n;
    final o = ref.watch(bookReaderOptionsProvider);
    final target = translateTarget(o);
    final text = widget.lookup.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ActionChip(
            avatar: const Icon(Icons.arrow_forward, size: 16),
            label: Text(languageName(target)),
            visualDensity: VisualDensity.compact,
            onPressed: () async {
              await pickTranslateLanguage(
                context,
                ref,
                source: _source ?? widget.lookup.lang,
              );
              if (mounted) setState(() => _translation = null);
            },
          ),
        ),
        Expanded(
          child: Platform.isIOS
              ? FutureBuilder<Map<Object?, Object?>?>(
                  future: _translate(),
                  builder: (context, r) {
                    if (r.connectionState != ConnectionState.done) {
                      return _spinner();
                    }
                    return _translated(context, r.data ?? const {}, target);
                  },
                )
              : _message(l10n.book_lookup_in_browser),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Platform.isIOS
              ? TextButton.icon(
                  icon: const Icon(Icons.translate, size: 18),
                  label: Text(l10n.book_lookup_translate_ios),
                  onPressed: () => lookupChannel<void>('showTranslation', text),
                )
              : TextButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Google Translate'),
                  onPressed: () => launchUrl(
                    Uri.https('translate.google.com', '/', {
                      'sl': 'auto',
                      'tl': switch (target) {
                        'zh-Hans' => 'zh-CN',
                        'zh-Hant' => 'zh-TW',
                        _ => target,
                      },
                      'op': 'translate',
                      'text': text,
                    }),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _translated(
    BuildContext context,
    Map<Object?, Object?> r,
    String target,
  ) {
    final l10n = context.l10n;
    final source = '${r['source'] ?? widget.lookup.lang}';
    if (r['text'] case final String text) {
      return ListView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        children: [
          SelectableText(text, style: Theme.of(context).textTheme.titleMedium),
        ],
      );
    }
    final retry = TextButton(
      onPressed: () => setState(() => _translation = null),
      child: Text(l10n.retry),
    );
    final pair = '${languageName(source)} → ${languageName(target)}';
    return switch (r['status']) {
      'download' => _message(
        l10n.book_lookup_needs_download(pair),
        action: FilledButton.tonalIcon(
          icon: const Icon(Icons.download, size: 18),
          label: Text(l10n.book_lookup_download),
          onPressed: () async {
            final ready = await lookupChannel<bool>('download', {
              'source': source,
              'target': target,
              'title': l10n.book_lookup_downloading(pair),
            });
            if (ready == true && mounted) {
              setState(() => _translation = null);
            }
          },
        ),
      ),
      'unsupported' => _message(l10n.book_lookup_unsupported),
      'same' => _message(l10n.book_lookup_same(languageName(target))),
      _ => _message(l10n.book_lookup_translate_failed, action: retry),
    };
  }
}
