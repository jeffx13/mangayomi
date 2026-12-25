// AnkiMobile's link takes one note and comes back, so the next is opened on
// each return.
import 'package:url_launcher/url_launcher.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

Future<void> _sent(int id, String card, [int? note]) async {
  final word = vocabularyRepository.byId(id);
  if (word == null) return;
  word
    ..ankiSent = card
    ..ankiNote = note ?? word.ankiNote;
  await vocabularyRepository.save(word);
}

/// Stops at the first that Anki does not take.
Future<({int sent, int updated})> sendToAnkiConnect(
  List<VocabularyWord> words,
  AnkiTarget t,
  AppLocalizations l10n,
) async {
  final taken = {
    for (final w in vocabularyRepository.getAll())
      if (w.ankiNote != null) w.id!: w.ankiNote!,
  };
  var sent = 0, updated = 0;
  try {
    for (final w in words) {
      final card = ankiCard(w);
      final result = await sendThroughAnkiConnect(
        w,
        t,
        taken: {
          for (final MapEntry(:key, :value) in taken.entries)
            if (key != w.id) value,
        },
      );
      taken[w.id!] = result.note;
      await _sent(w.id!, card, result.note);
      sent++;
      if (result.updated) updated++;
    }
  } on AnkiUnreachable {
    botToast(l10n.anki_connect_missing, second: 5);
  } on AnkiRefused catch (e) {
    botToast(l10n.anki_failed(e.message), second: 5);
  }
  return (sent: sent, updated: updated);
}

/// Null when no send is under way.
List<int>? _queue;
var _arrived = 0;

/// Not heard of since, as a card refused: left to the end of the next send.
final _unanswered = <int>{};

Future<void> addToAnkiMobile(
  VocabularyWord w,
  AnkiTarget t,
  AppLocalizations l10n,
) async {
  _queue = null;
  await _open(w, t, l10n, rest: false);
}

Future<void> sendToAnkiMobile(
  List<VocabularyWord> words,
  AnkiTarget t,
  AppLocalizations l10n,
) async {
  _queue = [
    for (final w in words)
      if (!_unanswered.contains(w.id)) w.id!,
    for (final w in words)
      if (_unanswered.contains(w.id)) w.id!,
  ];
  _arrived = 0;
  await _next(t, l10n);
}

Future<void> _next(AnkiTarget t, AppLocalizations l10n) async {
  final queue = _queue;
  while (queue != null && queue.isNotEmpty) {
    final word = vocabularyRepository.byId(queue.removeAt(0));
    if (word != null) return _open(word, t, l10n, rest: true);
  }
  _queue = null;
  if (_arrived > 0) botToast(l10n.anki_sent(_arrived), second: 3);
}

Future<void> _open(
  VocabularyWord w,
  AnkiTarget t,
  AppLocalizations l10n, {
  required bool rest,
}) async {
  _unanswered.add(w.id!);
  final opened = await launchUrl(
    ankiMobileLink(w, t, rest: rest),
    mode: LaunchMode.externalApplication,
  ).catchError((Object _) => false);
  if (opened) return;
  _queue = null;
  _unanswered.remove(w.id);
  botToast(l10n.anki_mobile_missing, second: 4);
}

/// AnkiMobile came back through [link] with a card added.
Future<void> ankiMobileReturned(
  Uri link,
  AnkiTarget t,
  AppLocalizations l10n,
) async {
  final id = int.tryParse(link.queryParameters['word'] ?? '');
  if (id == null) return;
  _unanswered.remove(id);
  final word = vocabularyRepository.byId(id);
  final card = link.queryParameters['card'];
  // Only the card as it is now: an edit made meanwhile is still to be sent.
  if (word != null && card == ankiCard(word)) await _sent(id, card!);
  if (link.queryParameters['rest'] == null) return;
  _arrived++;
  await _next(t, l10n);
}
