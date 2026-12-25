// Pure Dart, so it runs in VM tests.
import 'package:mangayomi/modules/lookup/dictionary.dart';

/// [own]'s senses and sounds stay, its base words' senses follow. [fetch] asks
/// the same dictionary, [hints] are the offline one's guesses.
Future<WordEntry?> withWordForms(
  String word,
  WordEntry? own, {
  required Future<WordEntry?> Function(String word) fetch,
  List<FormOf> hints = const [],
}) async {
  if (own != null && own.sections.isNotEmpty) return own;
  final mine = <DictSense>[];
  final given = <String, List<DictSense>>{};
  final named = <FormOf>[];
  for (final s in own?.senses ?? const <DictSense>[]) {
    final pointer = pointerIn(s.definition);
    if (pointer != null && pointer.base.toLowerCase() != word.toLowerCase()) {
      named.add(pointer);
    } else if (s.of case final of?) {
      (given[of.base] ??= []).add(s);
    } else {
      mine.add(s);
    }
  }
  named.addAll(irregularForms(word));
  final guesses = guessForms(word);

  // The base words whose senses the answer itself holds.
  final blocks = <List<DictSense>>[];
  for (final MapEntry(key: base, value: senses) in given.entries) {
    var form = senses.first.of!.form;
    final guessed = form.isEmpty;
    if (guessed) {
      form =
          [
            ...named,
            ...guesses,
          ].where((f) => f.base == base.toLowerCase()).firstOrNull?.form ??
          '';
    }
    final fit = senses.where((s) => _fits(s.part, form)).toList();
    final kept = fit.isEmpty ? senses : fit;
    final of = (base: base, form: guessed ? _narrow(form, kept) : form);
    blocks.add([for (final s in kept) s.ofWord(of)]);
  }

  WordEntry? fetched;
  WordEntry? inSections;
  Future<bool> add(FormOf f, {bool guessed = false}) async {
    final entry = await fetch(f.base);
    if (entry == null) return false;
    if (entry.sections.isNotEmpty) {
      // Apple's dictionaries have no parts of speech to check.
      if (own == null) {
        inSections ??= entry.copyWith(word: word, base: f.base, form: f.form);
      }
      return own == null;
    }
    final plain = entry.senses.where((s) => s.of == null);
    // A phrase's entry often names no part of speech; finding it is proof
    // enough.
    final phrase = f.base.contains(' ');
    final fit = [
      for (final s in plain.isEmpty ? entry.senses : plain)
        if ((phrase || _fits(s.part, f.form)) &&
            pointerIn(s.definition) == null)
          s,
    ];
    if (fit.isEmpty) return false;
    fetched ??= entry;
    final of = (base: f.base, form: guessed ? _narrow(f.form, fit) : f.form);
    blocks.add([for (final s in fit) s.ofWord(of)]);
    return true;
  }

  var told = blocks.length;
  try {
    for (final f in _joined(named)) {
      if (!given.keys.any((b) => b.toLowerCase() == f.base)) await add(f);
    }
    told = blocks.length;
    // An adjective or a noun made of a verb ("barreled") shows the verb too.
    final needsVerb =
        RegExp(r'(ed|ing)$').hasMatch(word.split(' ').first) &&
        !mine.any((s) => partFamily(s.part) == 'v.');
    if (blocks.isEmpty && (mine.isEmpty || needsVerb)) {
      final tried = <String>{};
      for (final f in [...hints, ...guesses]) {
        if (mine.isNotEmpty && !RegExp('[pdi]').hasMatch(f.form)) continue;
        if (tried.add(f.base) && await add(f, guessed: true)) break;
      }
    }
  } catch (_) {
    // With something of its own to show, a base word can wait.
    if (mine.isEmpty && blocks.isEmpty) rethrow;
  }
  if (inSections != null && blocks.isEmpty) return inSections;

  final senses = [...mine, for (final b in blocks) ...b];
  final from = own ?? fetched;
  if (senses.isEmpty || from == null) return own;
  // A guess under the word's own senses doesn't make the word a form of it.
  final primary = told > 0 || mine.isEmpty
      ? blocks.firstOrNull?.first.of
      : null;
  return WordEntry(
    word: own?.word ?? word,
    source: from.source,
    base: primary?.base,
    form: primary?.form ?? '',
    uk: own?.uk,
    us: own?.us,
    senses: senses,
    english: from.english,
    audioUk: own?.audioUk,
    audioUs: own?.audioUs,
    blurb: from.blurb,
    synonyms: from.synonyms,
    instead: from.instead,
  );
}

/// The parts of speech that have each of ECDICT's forms.
const _partsOf = {
  'p': ['v.'],
  'd': ['v.'],
  'i': ['v.'],
  '3': ['v.'],
  's': ['n.'],
  'r': ['adj.', 'adv.'],
  't': ['adj.', 'adv.'],
};

bool _fits(String part, String form) =>
    form.isEmpty ||
    form.split('').any((c) => _partsOf[c]?.contains(partFamily(part)) ?? true);

/// Drops letters no sense can be: "s3" off a final s is plural, third or both.
String _narrow(String form, List<DictSense> senses) {
  final left = form
      .split('')
      .where((c) => senses.any((s) => _fits(s.part, c)))
      .join();
  return left.isEmpty ? form : left;
}

List<FormOf> _joined(List<FormOf> forms) {
  final by = <String, String>{};
  for (final f in forms) {
    by[f.base] = {...?by[f.base]?.split(''), ...f.form.split('')}.join();
  }
  return [for (final e in by.entries) (base: e.key, form: e.value)];
}

const _kinds = {
  'past participle': 'd',
  'present participle': 'i',
  'past tense': 'p',
  'past simple': 'p',
  'simple past': 'p',
  'past': 'p',
  'plural': 's',
  r'third[- ]person singular(?: simple)?(?: present)?(?: tense)?': '3',
  'comparative': 'r',
  'superlative': 't',
};

final _kind = '(?:${_kinds.keys.join('|')})';
final _pointer = RegExp(
  "^(?:[a-z'\\-]+ is )?(?:(?:the|a) )?"
  '($_kind(?:(?: form)?(?:,? and |, | & | or )(?:the )?$_kind)*)'
  '(?: form)? of (?:the (?:verb|noun|adjective) )?'
  // One word, or a phrasal verb: "the past of one's life" points nowhere.
  "['‘\"]?([a-z][a-z\\-]*(?: (?:${phrasalParticles.join('|')}))*)['’\"]?[0-9]*[.]?\$",
  caseSensitive: false,
);

/// "past simple of take" points at take; null for a definition of its own.
FormOf? pointerIn(String definition) {
  final m = _pointer.firstMatch(definition);
  if (m == null) return null;
  final said = RegExp(_kind, caseSensitive: false).allMatches(m[1]!);
  return (
    base: m[2]!.toLowerCase(),
    form: {
      for (final s in said)
        for (final MapEntry(:key, :value) in _kinds.entries)
          if (RegExp('^$key\$', caseSensitive: false).hasMatch(s[0]!)) value,
    }.join(),
  );
}

/// A verb, its past and past participle; "-" for a regular one.
const _verbs = '''
abide abode abode
arise arose arisen
awake awoke awoken
bear bore born/borne
beat beat beaten
become became become
befall befell befallen
beget begot begotten
begin began begun
behold beheld beheld
bend bent bent
beseech besought besought
bespeak bespoke bespoken
bestride bestrode bestridden
bid bade bidden
bind bound bound
bite bit bitten
bleed bled bled
blow blew blown
break broke broken
breed bred bred
bring brought brought
build built built
burn burnt burnt
buy bought bought
catch caught caught
choose chose chosen
cling clung clung
clothe clad clad
come came come
creep crept crept
deal dealt dealt
dig dug dug
dive dove -
do did done
draw drew drawn
dream dreamt dreamt
drink drank drunk
drive drove driven
dwell dwelt dwelt
eat ate eaten
fall fell fallen
feed fed fed
feel felt felt
fight fought fought
find found found
flee fled fled
fling flung flung
fly flew flown
forbid forbade/forbad forbidden
foresee foresaw foreseen
foretell foretold foretold
forget forgot forgotten
forgive forgave forgiven
forgo forwent forgone
forsake forsook forsaken
forswear forswore forsworn
freeze froze frozen
get got got/gotten
give gave given
go went gone
grind ground ground
grow grew grown
hang hung hung
have had had
hear heard heard
hew - hewn
hide hid hidden
hold held held
inlay inlaid inlaid
interweave interwove interwoven
keep kept kept
kneel knelt knelt
know knew known
lade - laden
lay laid laid
lead led led
lean leant leant
leap leapt leapt
learn learnt learnt
leave left left
lend lent lent
lie lay lain
light lit lit
lose lost lost
make made made
mean meant meant
meet met met
mislay mislaid mislaid
mislead misled misled
mistake mistook mistaken
misunderstand misunderstood misunderstood
mow - mown
outdo outdid outdone
outgrow outgrew outgrown
overcome overcame overcome
overdo overdid overdone
overhang overhung overhung
overhear overheard overheard
override overrode overridden
overrun overran overrun
oversee oversaw overseen
oversleep overslept overslept
overtake overtook overtaken
overthrow overthrew overthrown
partake partook partaken
pay paid paid
pen pent pent
plead pled pled
prove - proven
rebuild rebuilt rebuilt
remake remade remade
repay repaid repaid
retell retold retold
rethink rethought rethought
rewrite rewrote rewritten
ride rode ridden
ring rang rung
rise rose risen
run ran run
saw - sawn
say said said
see saw seen
seek sought sought
sell sold sold
send sent sent
sew - sewn
shake shook shaken
shear - shorn
shine shone shone
shoe shod shod
shoot shot shot
show - shown
shrink shrank/shrunk shrunk/shrunken
sing sang sung
sink sank sunk/sunken
sit sat sat
slay slew slain
sleep slept slept
slide slid slid
sling slung slung
slink slunk slunk
smell smelt smelt
smite smote smitten
sow - sown
speak spoke spoken
speed sped sped
spell spelt spelt
spend spent spent
spill spilt spilt
spin spun/span spun
spit spat spat
spoil spoilt spoilt
spring sprang sprung
stand stood stood
steal stole stolen
stick stuck stuck
sting stung stung
stink stank stunk
strew - strewn
stride strode stridden
strike struck struck/stricken
string strung strung
strive strove striven
swear swore sworn
sweep swept swept
swell - swollen
swim swam swum
swing swung swung
take took taken
teach taught taught
tear tore torn
tell told told
think thought thought
throw threw thrown
tread trod trodden
unbind unbound unbound
undergo underwent undergone
understand understood understood
undertake undertook undertaken
undo undid undone
unwind unwound unwound
uphold upheld upheld
wake woke woken
waylay waylaid waylaid
wear wore worn
weave wove woven
weep wept wept
win won won
wind wound wound
withdraw withdrew withdrawn
withhold withheld withheld
withstand withstood withstood
wring wrung wrung
write wrote written
''';

/// A word, then its plurals.
const _plurals = '''
analysis analyses
appendix appendices
axe axes
axis axes
bacterium bacteria
base bases
basis bases
cactus cacti
calf calves
child children
crisis crises
criterion criteria
curriculum curricula
datum data
die dice
elf elves
foot feet
fungus fungi
gentleman gentlemen
goose geese
half halves
hoof hooves
index indices
knife knives
leaf leaves
life lives
loaf loaves
louse lice
man men
medium media
memorandum memoranda
mouse mice
nucleus nuclei
oasis oases
ox oxen
penny pence
person people
phenomenon phenomena
radius radii
scarf scarves
self selves
sheaf sheaves
shelf shelves
stimulus stimuli
stratum strata
syllabus syllabi
thesis theses
thief thieves
tooth teeth
wife wives
wolf wolves
woman women
''';

/// Forms of their own kind: a word, its base and the letters.
const _others = '''
am be 3
are be 3
is be 3
has have 3
does do 3
goes go 3
halves halve 3
leaves leave 3
lives live 3
shelves shelve 3
skied ski pd
better good r
better well r
best good t
best well t
worse bad r
worst bad t
farther far r
further far r
farthest far t
furthest far t
elder old r
eldest old t
''';

final Map<String, List<FormOf>> _irregular = () {
  final out = <String, List<FormOf>>{};
  void add(String word, String base, String form) {
    if (word != base) (out[word] ??= []).add((base: base, form: form));
  }

  for (final line in _verbs.trim().split('\n')) {
    final [base, past, participle] = line.split(' ');
    final pasts = past == '-' ? const <String>[] : past.split('/');
    final participles = participle == '-'
        ? const <String>[]
        : participle.split('/');
    for (final w in {...pasts, ...participles}) {
      add(
        w,
        base,
        '${pasts.contains(w) ? 'p' : ''}${participles.contains(w) ? 'd' : ''}',
      );
    }
  }
  for (final line in _plurals.trim().split('\n')) {
    final [base, ...plurals] = line.split(' ');
    for (final w in plurals) {
      add(w, base, 's');
    }
  }
  for (final line in _others.trim().split('\n')) {
    final [word, base, form] = line.split(' ');
    add(word, base, form);
  }
  return out;
}();

/// A phrase goes by its verb ("took off").
List<FormOf> irregularForms(String word) {
  final w = word.trim().toLowerCase();
  final at = w.indexOf(' ');
  if (at < 0) return _irregular[w] ?? const [];
  return [
    for (final f in _irregular[w.substring(0, at)] ?? const <FormOf>[])
      if (RegExp('[pd3]').hasMatch(f.form))
        (base: '${f.base}${w.substring(at)}', form: f.form),
  ];
}

/// Words that only look made of a verb.
const _notForms = {'ceiling', 'during', 'evening', 'shilling'};

/// By spelling alone, likeliest first; a phrase by its first word ("turned
/// off") or its last ("ice creams").
List<FormOf> guessForms(String word) {
  final words = word.trim().toLowerCase().split(RegExp(r'\s+'));
  if (words.length == 1) return _guess(words.single);
  final first = words.first, last = words.last;
  return [
    for (final f in _guess(first))
      (base: [f.base, ...words.skip(1)].join(' '), form: f.form),
    for (final f in _guess(last))
      (base: [...words.take(words.length - 1), f.base].join(' '), form: f.form),
  ].take(3).toList();
}

List<FormOf> _guess(String w) {
  if (!RegExp(r'^[a-z\-]+$').hasMatch(w) || _notForms.contains(w)) {
    return const [];
  }
  final out = <FormOf>[];
  void add(String base, String form) {
    if (base.length > 1 && base != w && out.every((f) => f.base != base)) {
      out.add((base: base, form: form));
    }
  }

  String cut(int n) => w.length > n ? w.substring(0, w.length - n) : '';
  bool vowel(String s, int i) => 'aeiou'.contains(s[i]);
  bool doubled(String s) =>
      s.length > 2 &&
      s[s.length - 1] == s[s.length - 2] &&
      !vowel(s, s.length - 1);

  // "hopp" of "hopped", in the spellings the stem may have had.
  void ending(String stem, String form) {
    final n = stem.length;
    // "th" of "thing" is no verb's stem.
    if (n < 2 || !RegExp('[aeiouy]').hasMatch(stem)) return;
    if (doubled(stem)) {
      final once = stem.substring(0, n - 1);
      // "buzz" and "fall" double on their own, "hopp" doesn't.
      final keeps = 'lsfz'.contains(stem[n - 1]);
      add(keeps ? stem : once, form);
      add(keeps ? once : stem, form);
    } else if (stem.endsWith('ck')) {
      add(stem, form);
      add(stem.substring(0, n - 1), form);
      add('${stem}e', form);
    } else if (!'wxy'.contains(stem[n - 1]) &&
        !vowel(stem, n - 1) &&
        vowel(stem, n - 2) &&
        (n < 3 || !vowel(stem, n - 3))) {
      // "hop" of "hoped" had an e, or it would be "hopped".
      add('${stem}e', form);
      add(stem, form);
    } else {
      add(stem, form);
      add('${stem}e', form);
    }
  }

  if (w.endsWith('ied') || w.endsWith('ies')) {
    final form = w.endsWith('d') ? 'p' : 's3';
    add('${cut(3)}y', form);
    add(cut(1), form);
  } else if (w.endsWith('ed')) {
    ending(cut(2), 'p');
  } else if (w.endsWith('ing')) {
    if (w.endsWith('ying')) add('${cut(4)}ie', 'i');
    ending(cut(3), 'i');
  } else if (w.endsWith('ier')) {
    add('${cut(3)}y', 'r');
  } else if (w.endsWith('iest')) {
    add('${cut(4)}y', 't');
  } else if (w.endsWith('er')) {
    ending(cut(2), 'r');
  } else if (w.endsWith('est')) {
    ending(cut(3), 't');
  } else if (w.endsWith('s') && !w.endsWith('ss')) {
    add(cut(1), 's3');
    if (w.endsWith('es')) {
      add(cut(2), 's3');
      if (doubled(cut(2))) add(cut(3), 's3');
    }
  }
  return out.take(3).toList();
}
