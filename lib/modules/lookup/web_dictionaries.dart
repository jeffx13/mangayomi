// Read from the pages the sites show a reader, parsed off the UI isolate. Pure
// Dart, so the parsers run in VM tests on saved pages.
import 'dart:convert';
import 'dart:isolate';

import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

String _t(Element? e) => squeeze(e?.text ?? '');

/// [e] itself counts.
Element? _up(Element? e, String cls) {
  for (var x = e; x != null; x = x.parent) {
    if (x.classes.contains(cls)) return x;
  }
  return null;
}

String? _ipa(String s) {
  final t = s.replaceAll(RegExp(r'^[\s/\[]+|[\s/\]]+$'), '').trim();
  // A variant written as a change to another ("pɚ-") is no pronunciation.
  return t.isEmpty || t.startsWith('-') || t.endsWith('-') ? null : t;
}

String? _absolute(String? url, String site) {
  if (url == null || url.trim().isEmpty) return null;
  final u = url.trim();
  if (u.startsWith('http')) return u;
  return u.startsWith('/') ? '$site$u' : '$site/$u';
}

String? _orNull(String s) => s.isEmpty ? null : s;

/// On another word's page ("coach" for "coaches") the sounds aren't the
/// query's.
WordEntry _entryOn(
  String query,
  String headword, {
  required String source,
  required List<DictSense> senses,
  String? uk,
  String? us,
  String? audioUk,
  String? audioUs,
  String? blurb,
}) {
  final own = headword.toLowerCase() == query.toLowerCase();
  final of = own ? null : (base: headword, form: '');
  return WordEntry(
    word: query,
    source: source,
    base: of?.base,
    uk: own ? uk : null,
    us: own ? us : null,
    senses: own ? senses : [for (final s in senses) s.ofWord(of)],
    audioUk: own ? audioUk : null,
    audioUs: own ? audioUs : null,
    blurb: blurb,
  );
}

String _slug(String word) => word
    .trim()
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'\s+'), '-');

String _cambridgeHeadword(Element e) {
  final h =
      e.querySelector('.di-title .headword') ??
      e.querySelector('.headword') ??
      e.querySelector('.hw');
  if (h == null) return '';
  final copy = h.clone(true);
  for (final o in copy.querySelectorAll('.obj')) {
    o.remove();
  }
  return _t(copy);
}

WordEntry? parseCambridge(String html, String query, {bool chinese = false}) {
  final doc = parse(html);
  final dict = doc.querySelector('.pr.dictionary') ?? doc.body;
  final entries = dict?.querySelectorAll('.entry-body__el') ?? const [];
  String? headword, uk, us, audioUk, audioUs;
  final senses = <DictSense>[];
  const site = 'https://dictionary.cambridge.org';
  for (final e in entries) {
    final header = e.querySelector('.pos-header');
    final word = _cambridgeHeadword(e);
    headword ??= _orNull(word);
    // Under an inflection's own note ("glinting") comes the whole entry of
    // the word it is of ("glint"), whose sounds are not the page's.
    final other =
        word.isNotEmpty && word.toLowerCase() != headword?.toLowerCase();
    final of = other ? (base: word, form: '') : null;
    final part = shortPart(_t(header?.querySelector('.pos')));
    if (!other) {
      uk ??= _ipa(_t(header?.querySelector('.uk .ipa')));
      us ??= _ipa(_t(header?.querySelector('.us .ipa')));
      audioUk ??= _absolute(
        header
            ?.querySelector('.uk source[type="audio/mpeg"]')
            ?.attributes['src'],
        site,
      );
      audioUs ??= _absolute(
        header
            ?.querySelector('.us source[type="audio/mpeg"]')
            ?.attributes['src'],
        site,
      );
    }
    for (final block in e.querySelectorAll('.def-block')) {
      if (_up(block, 'runon') != null) continue;
      final definition = _t(block.querySelector('.def'))
          .replaceFirst(RegExp(r'\s*:$'), '');
      final phrase = _up(block, 'phrase-block');
      final guide = phrase != null
          ? _t(phrase.querySelector('.phrase-title'))
          : _t(_up(block, 'dsense')?.querySelector('.guideword span'));
      final example = block.querySelector('.examp');
      String meaning = '';
      if (chinese) {
        final body = block.querySelector('.def-body');
        final own = body?.children.where((c) => c.classes.contains('trans'));
        meaning = _t(own?.firstOrNull).replaceAll(RegExp(r'\s*;\s*'), '；');
      }
      if (definition.isEmpty ||
          (definition.startsWith('→') && meaning.isEmpty)) {
        continue;
      }
      senses.add(
        DictSense(
          part,
          meaning,
          definition: definition,
          example: _orNull(_t(example?.querySelector('.eg'))),
          exampleMeaning: chinese
              ? _orNull(_t(example?.querySelector('.trans')))
              : null,
          guide: guide,
          level: _t(block.querySelector('.epp-xref')),
          of: of,
        ),
      );
    }
  }
  if (senses.isEmpty || headword == null) return null;
  return _entryOn(
    query,
    headword,
    source: chinese ? 'cambridge-zh' : 'cambridge',
    uk: uk,
    us: us,
    senses: senses,
    audioUk: audioUk,
    audioUs: audioUs,
  );
}

WordEntry? parseOxford(String html, String query) {
  final doc = parse(html);
  final top = doc.querySelector('.webtop');
  final headword = _t(top?.querySelector('.headword'));
  if (top == null || headword.isEmpty) return null;
  final part = shortPart(_t(top.querySelector('.pos')));
  final phrasal = part == 'phr. v.';
  final senses = <DictSense>[];
  for (final sense in doc.querySelectorAll('li.sense')) {
    if (_up(sense, 'idioms') != null ||
        (!phrasal && _up(sense, 'pv-g') != null)) {
      continue;
    }
    final definition = _t(sense.querySelector('.def'));
    if (definition.isEmpty) continue;
    senses.add(
      DictSense(
        part,
        '',
        definition: definition,
        example: _orNull(_t(sense.querySelector('.x'))),
        guide: _t(_up(sense, 'shcut-g')?.querySelector('.shcut')),
        level: (sense.attributes['cefr'] ?? '').toUpperCase(),
      ),
    );
  }
  if (senses.isEmpty) return null;
  String? audio(String cls) =>
      top.querySelector('.$cls [data-src-mp3]')?.attributes['data-src-mp3'];
  return _entryOn(
    query,
    headword,
    source: 'oxford',
    uk: _ipa(_t(top.querySelector('.phons_br .phon'))),
    us: _ipa(_t(top.querySelector('.phons_n_am .phon'))),
    senses: senses,
    audioUk: audio('phons_br'),
    audioUs: audio('phons_n_am'),
  );
}

Uri? oxfordNext(String html) {
  final canonical = parse(html)
      .querySelector('link[rel="canonical"]')
      ?.attributes['href'];
  final m = RegExp(r'^(.*_)(\d+)$').firstMatch(canonical ?? '');
  return m == null ? null : Uri.tryParse('${m[1]}${int.parse(m[2]!) + 1}');
}

WordEntry _merged(WordEntry a, WordEntry? b) => b == null
    ? a
    : WordEntry(
        word: a.word,
        source: a.source,
        base: a.base,
        form: a.form,
        uk: a.uk,
        us: a.us,
        senses: [...a.senses, ...b.senses],
        english: a.english,
        audioUk: a.audioUk,
        audioUs: a.audioUs,
      );

WordEntry? parseLongman(String html, String query) {
  final doc = parse(html);
  final entries = doc.querySelectorAll('.dictentry .ldoceEntry');
  String? headword, uk, us, audioUk, audioUs;
  final senses = <DictSense>[];
  for (final e in entries) {
    final head = e.querySelector('.Head');
    headword ??= _orNull(_t(head?.querySelector('.HWD')));
    final part = shortPart(_t(head?.querySelector('.POS')));
    uk ??= _ipa(_t(head?.querySelector('.PRON')));
    final variant = _t(head?.querySelector('.AMEVARPRON')).replaceAll(r'$', '');
    // A stress pattern ("ˈ. .") or a change to part of the word ("-ˈkrim") is
    // no pronunciation of its own.
    if (us == null &&
        !variant.contains('-') &&
        RegExp(r'[\p{Ll}\p{Lu}\p{Lo}]', unicode: true).hasMatch(variant)) {
      us = _ipa(variant);
    }
    audioUk ??= head?.querySelector('.brefile')?.attributes['data-src-mp3'];
    audioUs ??= head?.querySelector('.amefile')?.attributes['data-src-mp3'];
    for (final sense in e.querySelectorAll('.Sense')) {
      final definition = _t(sense.querySelector('.DEF'));
      if (definition.isEmpty) continue;
      senses.add(
        DictSense(
          part,
          '',
          definition: definition,
          example: _orNull(_t(sense.querySelector('.EXAMPLE'))),
          guide: _t(sense.querySelector('.SIGNPOST')),
        ),
      );
    }
  }
  if (senses.isEmpty || headword == null) return null;
  return _entryOn(
    query,
    headword,
    source: 'longman',
    uk: uk,
    us: us,
    senses: senses,
    audioUk: audioUk,
    audioUs: audioUs,
  );
}

WordEntry? parseVocabulary(String html, String query) {
  final doc = parse(html);
  final headword = _t(doc.querySelector('#hdr-word-area'));
  final senses = <DictSense>[];
  for (final li in doc.querySelectorAll('.word-definitions li.sense')) {
    final definition = li.children
        .where((c) => c.classes.contains('definition'))
        .firstOrNull;
    if (definition == null) continue;
    final part = _t(definition.querySelector('.pos-icon'));
    final text = squeeze(
      definition.nodes
          .where((n) => n is! Element || !n.classes.contains('pos-icon'))
          .map((n) => n.text ?? '')
          .join(),
    );
    if (text.isEmpty) continue;
    final example = _t(li.querySelector('.defContent .example'))
        .replaceAll(RegExp('^[“"]|[”"]\$'), '');
    senses.add(
      DictSense(
        shortPart(part),
        '',
        definition: text,
        example: _orNull(example),
      ),
    );
  }
  if (headword.isEmpty || senses.isEmpty) return null;
  String? uk, us, audioUk, audioUs;
  for (final block in doc.querySelectorAll('.ipa-with-audio')) {
    final ipa = _ipa(_t(block.querySelector('.span-replace-h3')));
    if (block.querySelector('.us-flag-icon') != null) {
      us = ipa;
      final id = block.querySelector('[data-audio]')?.attributes['data-audio'];
      if (id != null) audioUs = 'https://audio.vocab.com/1.0/us/$id.mp3';
    } else if (block.querySelector('.uk-flag-icon') != null) {
      uk = ipa;
      audioUk = block.querySelector('audio')?.attributes['src'];
    }
  }
  final blurb = [
    _t(doc.querySelector('p.short')),
    _t(doc.querySelector('p.long')),
  ].where((p) => p.isNotEmpty).join('\n\n');
  return _entryOn(
    query,
    headword,
    source: 'vocabulary',
    uk: uk,
    us: us,
    senses: senses,
    audioUk: audioUk,
    audioUs: audioUs,
    blurb: _orNull(blurb),
  );
}

/// The advanced senses, or else the short ones.
WordEntry? parseBing(String html, String query) {
  final doc = parse(html);
  final qdef = doc.querySelector('.qdef');
  final headword = _t(qdef?.querySelector('.hd_div strong'));
  if (qdef == null || headword.isEmpty) return null;
  String? bracket(String s) {
    final m = RegExp(r'\[(.*)\]').firstMatch(s);
    return m == null ? null : _ipa(m[1]!);
  }

  const site = 'https://cn.bing.com';
  final senses = <DictSense>[];
  for (final seg in doc.querySelectorAll('#authid .each_seg')) {
    final part = _t(seg.querySelector('.pos'));
    for (final row in seg.querySelectorAll('.de_seg > *')) {
      if (row.classes.contains('se_lis')) {
        final meaning = _t(row.querySelector('.bil'));
        final definition = _t(row.querySelector('.val'));
        if (meaning.isEmpty && definition.isEmpty) continue;
        senses.add(DictSense(part, meaning, definition: definition));
      } else if (row.classes.contains('li_exs') && senses.isNotEmpty) {
        final last = senses.removeLast();
        senses.add(
          DictSense(
            last.part,
            last.meaning,
            definition: last.definition,
            example: _orNull(_t(row.querySelector('.val_ex'))),
            exampleMeaning: _orNull(_t(row.querySelector('.bil_ex'))),
          ),
        );
      }
    }
  }
  if (senses.isEmpty) {
    for (final li in qdef.querySelectorAll('ul > li')) {
      final pos = li.querySelector('.pos');
      // "网络": glosses from the web, not the dictionary.
      if (pos == null || pos.classes.contains('web')) continue;
      final defs = _t(li.querySelector('.def'));
      for (final meaning in defs.split('；')) {
        if (meaning.trim().isNotEmpty) {
          senses.add(DictSense(_t(pos), meaning.trim()));
        }
      }
    }
  }
  if (senses.isEmpty) return null;
  return _entryOn(
    query,
    headword,
    source: 'bing',
    uk: bracket(_t(qdef.querySelector('.hd_pr'))),
    us: bracket(_t(qdef.querySelector('.hd_prUS'))),
    senses: senses,
    audioUk: _absolute(
      qdef.querySelector('#bigaud_uk')?.attributes['data-mp3link'],
      site,
    ),
    audioUs: _absolute(
      qdef.querySelector('#bigaud_us')?.attributes['data-mp3link'],
      site,
    ),
  );
}

/// The `dt=md`, `dt=ss`, `dt=ex`, `dj=1` response.
WordEntry? parseGoogleDefinitions(String query, Map<String, dynamic> json) {
  String clean(Object? s) =>
      squeeze('${s ?? ''}'.replaceAll(RegExp('<[^>]+>'), ''));
  final examples = <String, String>{
    for (final e
        in ((json['examples'] as Map?)?['example'] as List? ?? const [])
            .whereType<Map>())
      '${e['definition_id']}': clean(e['text']),
  };
  final senses = <DictSense>[];
  for (final d in (json['definitions'] as List? ?? const []).whereType<Map>()) {
    // The word these definitions belong to, when it isn't the query.
    final base = d['base_form'] as String?;
    final of = base == null || base.toLowerCase() == query.toLowerCase()
        ? null
        : (base: base, form: '');
    final part = shortPart('${d['pos'] ?? ''}');
    for (final e in (d['entry'] as List? ?? const []).whereType<Map>()) {
      final gloss = clean(e['gloss']);
      if (gloss.isEmpty) continue;
      final example = clean(e['example']);
      senses.add(
        DictSense(
          part,
          '',
          definition: gloss,
          example: example.isNotEmpty
              ? example
              : examples['${e['definition_id']}'],
          of: of,
        ),
      );
    }
  }
  if (senses.isEmpty) return null;
  final synonyms = <String>{
    for (final s in (json['synsets'] as List? ?? const []).whereType<Map>())
      for (final e in (s['entry'] as List? ?? const []).whereType<Map>())
        ...(e['synonym'] as List? ?? const []).whereType<String>(),
  }.take(8).toList();
  return WordEntry(
    word: query,
    source: 'google',
    base: senses.map((s) => s.of?.base).nonNulls.firstOrNull,
    senses: senses,
    synonyms: synonyms,
  );
}

final _entries = <String, Future<WordEntry?>>{};

/// Cached; failures are retried next time.
Future<WordEntry?> _cached(
  String source,
  String word,
  Future<WordEntry?> Function() fetch,
) {
  final key = '$source|$word';
  return _entries[key] ??= fetch()
      .whenComplete(() => trimCache(_entries, 100))
      .catchError((Object e) {
        _entries.remove(key);
        throw e;
      });
}

/// With [within], a redirect is followed only under that path ("coaches" to
/// coach); one elsewhere, to a search or front page, means there is no page.
Future<String?> _page(Uri uri, {String? within}) async {
  var at = uri;
  for (var hop = 0; ; hop++) {
    try {
      return await lookupGet(
        at,
        headers: {'Accept-Language': 'en'},
        followRedirects: within == null,
      );
    } on LookupRedirect catch (r) {
      final to = r.to.path;
      if (hop > 0 || !to.startsWith(within!) || to == within || to == at.path) {
        return null;
      }
      at = Uri(scheme: 'https', host: at.host, path: to);
    }
  }
}

/// A real miss is a 404, so a page without [marker] means the site changed and
/// the next dictionary should answer.
void _expectMarkup(String body, String marker, String host) {
  if (!body.contains(marker)) throw LookupPageChanged(host);
}

/// Null when it has none; inflections.dart adds the base words'.
Future<WordEntry?> webEntry(
  String source,
  String word,
) => _cached(source, word, () async {
  final w = word.trim();
  switch (source) {
    case 'cambridge' || 'cambridge-zh':
      final chinese = source == 'cambridge-zh';
      final dict =
          '/dictionary/${chinese ? 'english-chinese-simplified' : 'english'}/';
      final body = await _page(
        Uri.https('dictionary.cambridge.org', '$dict${_slug(w)}'),
        within: dict,
      );
      if (body == null) return null;
      _expectMarkup(body, 'entry-body__el', 'dictionary.cambridge.org');
      return Isolate.run(() => parseCambridge(body, w, chinese: chinese));
    case 'oxford':
      final body = await _page(
        Uri.https(
          'www.oxfordlearnersdictionaries.com',
          '/search/english/direct/',
          {'q': w},
        ),
      );
      if (body == null) return null;
      final (entry, next) = await Isolate.run(
        () => (parseOxford(body, w), oxfordNext(body)),
      );
      if (entry == null || next == null) return entry;
      final other = await _page(next).then(
        (b) => b == null ? null : Isolate.run(() => parseOxford(b, w)),
        onError: (Object _) => null,
      );
      return _merged(entry, other);
    case 'longman':
      final body = await _page(
        Uri.https('www.ldoceonline.com', '/dictionary/${_slug(w)}'),
        within: '/dictionary/',
      );
      if (body == null) return null;
      _expectMarkup(body, 'ldoceEntry', 'www.ldoceonline.com');
      return Isolate.run(() => parseLongman(body, w));
    case 'vocabulary':
      final body = await _page(
        Uri.https('www.vocabulary.com', '/dictionary/$w'),
      );
      if (body == null) return null;
      return Isolate.run(() => parseVocabulary(body, w));
    case 'bing':
      Future<WordEntry?> get(String x) async {
        final body = await _page(
          Uri.https('cn.bing.com', '/dict/search', {'q': x, 'mkt': 'zh-CN'}),
        );
        if (body == null) return null;
        return Isolate.run(() => parseBing(body, w));
      }
      final own = await get(w);
      // An inflected word's page has only short senses; its base word's
      // has the advanced ones, with English.
      final base = own?.base;
      if (own == null ||
          base == null ||
          own.senses.any((s) => s.definition.isNotEmpty)) {
        return own;
      }
      final full = await get(base).then((e) => e, onError: (Object _) => null);
      return full == null || full.senses.every((s) => s.definition.isEmpty)
          ? own
          : full;
    case 'google':
      final body = await lookupGet(
        Uri.https('translate.googleapis.com', '/translate_a/single', {
          'client': 'gtx',
          'sl': 'en',
          'tl': 'en',
          'dj': '1',
          'dt': ['md', 'ss', 'ex'],
          'q': w,
        }),
      );
      if (body == null) return null;
      return parseGoogleDefinitions(
        w,
        jsonDecode(body) as Map<String, dynamic>,
      );
  }
  throw ArgumentError.value(source, 'source');
});
