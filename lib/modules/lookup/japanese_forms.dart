// What a Japanese verb or adjective as written may be the form of. Pure Dart.

/// A word [form] may come from, of the class [kind]: v1, v5, vk, vs or adj-i,
/// as Yomitan's dictionaries name them.
typedef JapaneseForm = ({String base, String kind});

/// An ending [from] that stands for [to]: the word is then a [kind], and the
/// ending itself conjugates as [then], or not at all where that is empty.
typedef _Rule = ({String from, String to, String kind, String then});

// The last kana of each godan verb with its a, i, e and o stems and its て
// and た forms.
const _godan = [
  ('う', 'わ', 'い', 'え', 'お', 'って'),
  ('く', 'か', 'き', 'け', 'こ', 'いて'),
  ('ぐ', 'が', 'ぎ', 'げ', 'ご', 'いで'),
  ('す', 'さ', 'し', 'せ', 'そ', 'して'),
  ('つ', 'た', 'ち', 'て', 'と', 'って'),
  ('ぬ', 'な', 'に', 'ね', 'の', 'んで'),
  ('ぶ', 'ば', 'び', 'べ', 'ぼ', 'んで'),
  ('む', 'ま', 'み', 'め', 'も', 'んで'),
  ('る', 'ら', 'り', 'れ', 'ろ', 'って'),
];

/// Endings on the stem that conjugate on: what stands there, and as what.
const _onA = [
  ('ない', 'adj-i'),
  ('ぬ', ''),
  ('ず', ''),
  ('れる', 'v1'),
  ('せる', 'v1'),
  ('される', 'v1'),
];
const _onI = [
  ('ます', ''),
  ('ました', ''),
  ('ません', ''),
  ('ませんでした', ''),
  ('ましょう', ''),
  ('たい', 'adj-i'),
  ('ながら', ''),
  ('すぎる', 'v1'),
  ('そう', ''),
  ('なさい', ''),
];

/// What goes on a て form, which is written here with て.
const _onTe = [
  ('いる', 'v1'),
  ('る', 'v1'),
  ('ある', 'v5'),
  ('おく', 'v5'),
  ('しまう', 'v5'),
  ('いく', 'v5'),
  ('くる', 'vk'),
  ('ください', ''),
  ('も', ''),
];

final List<_Rule> _rules = [
  for (final (end, a, i, e, o, te) in _godan) ...[
    for (final (on, then) in _onA)
      (from: '$a$on', to: end, kind: 'v5', then: then),
    for (final (on, then) in _onI)
      (from: '$i$on', to: end, kind: 'v5', then: then),
    (from: i, to: end, kind: 'v5', then: ''),
    (from: '$eる', to: end, kind: 'v5', then: 'v1'),
    (from: '$eば', to: end, kind: 'v5', then: ''),
    (from: e, to: end, kind: 'v5', then: ''),
    (from: '$oう', to: end, kind: 'v5', then: ''),
    (from: te, to: end, kind: 'v5', then: 'te'),
    (from: _past(te), to: end, kind: 'v5', then: ''),
    (from: '${_past(te)}ら', to: end, kind: 'v5', then: ''),
    (from: '${_past(te)}り', to: end, kind: 'v5', then: ''),
  ],
  // 行く alone does not follow the く verbs.
  for (final iku in ['行', 'い']) ...[
    (from: '$ikuって', to: '$ikuく', kind: 'v5', then: 'te'),
    (from: '$ikuった', to: '$ikuく', kind: 'v5', then: ''),
  ],
  for (final (on, then) in _onI) (from: on, to: 'る', kind: 'v1', then: then),
  for (final (on, then) in const [
    ('ない', 'adj-i'),
    ('ぬ', ''),
    ('ず', ''),
    ('られる', 'v1'),
    ('させる', 'v1'),
    ('れる', 'v1'),
    ('ろ', ''),
    ('よ', ''),
    ('れば', ''),
    ('よう', ''),
  ])
    (from: on, to: 'る', kind: 'v1', then: then),
  (from: 'て', to: 'る', kind: 'v1', then: 'te'),
  (from: 'た', to: 'る', kind: 'v1', then: ''),
  (from: 'たら', to: 'る', kind: 'v1', then: ''),
  (from: 'たり', to: 'る', kind: 'v1', then: ''),
  (from: '', to: 'る', kind: 'v1', then: ''),
  for (final (on, then) in _onTe) ...[
    (from: 'て$on', to: 'て', kind: 'te', then: then),
    (from: 'で$on', to: 'で', kind: 'te', then: then),
  ],
  (from: 'ちゃう', to: 'て', kind: 'te', then: 'v5'),
  (from: 'じゃう', to: 'で', kind: 'te', then: 'v5'),
  (from: 'とく', to: 'て', kind: 'te', then: 'v5'),
  // する and the nouns that take it.
  for (final (from, then) in const [
    ('しない', 'adj-i'),
    ('します', ''),
    ('しました', ''),
    ('しません', ''),
    ('しませんでした', ''),
    ('しましょう', ''),
    ('したい', 'adj-i'),
    ('される', 'v1'),
    ('させる', 'v1'),
    ('できる', 'v1'),
    ('して', 'te'),
    ('した', ''),
    ('したら', ''),
    ('したり', ''),
    ('すれば', ''),
    ('しろ', ''),
    ('せよ', ''),
    ('しよう', ''),
    ('し', ''),
    ('する', 'vs'),
  ]) ...[
    if (from != 'する') (from: from, to: 'する', kind: 'vs', then: then),
    (from: from, to: '', kind: 'vs', then: then),
  ],
  for (final (from, to) in const [('こ', 'くる'), ('来', '来る')])
    for (final (on, then) in const [
      ('ない', 'adj-i'),
      ('られる', 'v1'),
      ('させる', 'v1'),
      ('よう', ''),
    ])
      (from: '$from$on', to: to, kind: 'vk', then: then),
  for (final (from, to) in const [('き', 'くる'), ('来', '来る')]) ...[
    for (final (on, then) in _onI)
      (from: '$from$on', to: to, kind: 'vk', then: then),
    (from: '$fromて', to: to, kind: 'vk', then: 'te'),
    (from: '$fromた', to: to, kind: 'vk', then: ''),
    (from: '$fromたら', to: to, kind: 'vk', then: ''),
  ],
  (from: 'こい', to: 'くる', kind: 'vk', then: ''),
  (from: 'くれば', to: 'くる', kind: 'vk', then: ''),
  for (final (from, then) in const [
    ('くない', 'adj-i'),
    ('かった', ''),
    ('かったら', ''),
    ('くて', 'te'),
    ('ければ', ''),
    ('く', ''),
    ('さ', ''),
    ('そう', ''),
    ('すぎる', 'v1'),
    ('かろう', ''),
  ])
    (from: from, to: 'い', kind: 'adj-i', then: then),
];

String _past(String te) =>
    '${te.substring(0, te.length - 1)}${te.endsWith('で') ? 'だ' : 'た'}';

/// The nearest first: fewer endings taken off.
List<JapaneseForm> japaneseForms(String word) {
  final found = <JapaneseForm>[];
  final seen = <String>{};
  // What is left, and what it is: null for the word as written.
  var next = <(String, String?)>[(word.trim(), null)];
  for (var depth = 0; depth < 5 && next.isNotEmpty; depth++) {
    final at = next;
    next = [];
    for (final (text, kind) in at) {
      for (final r in _rules) {
        // An ending that does not conjugate can only be the last one.
        if (kind != null && r.then != kind) continue;
        if (!text.endsWith(r.from)) continue;
        final base = '${text.substring(0, text.length - r.from.length)}${r.to}';
        if (base.isEmpty || base == text || !seen.add('$base ${r.kind}')) {
          continue;
        }
        if (r.kind != 'te') found.add((base: base, kind: r.kind));
        next.add((base, r.kind));
      }
    }
  }
  return found;
}

/// Whether a word of the classes [rules] can be a [kind]. A dictionary that
/// names none is taken at its word.
bool isOfKind(String rules, String kind) =>
    rules.trim().isEmpty || rules.split(' ').any((r) => r.startsWith(kind));
