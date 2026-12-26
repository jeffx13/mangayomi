// AnkiMobile's link takes one note and comes back, so the next is opened on
// each return.
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

/// Moves on with each card Anki has taken, for what shows that it is there.
final ankiTaken = ValueNotifier(0);

Future<void> _sent(int id, String card, [int? note]) async {
  final word = vocabularyRepository.byId(id);
  if (word == null) return;
  word
    ..ankiSent = card
    ..ankiNote = note ?? word.ankiNote;
  await vocabularyRepository.save(word);
  ankiTaken.value++;
}

/// While a card is made ready, its sound still being fetched: a second send
/// would open AnkiMobile twice.
final ankiPreparing = ValueNotifier(false);

/// The sound and picture of a word's card.
typedef AnkiMediaOf = Future<AnkiMedia> Function(VocabularyWord w);

Future<AnkiMedia> _none(VocabularyWord w) async => noAnkiMedia;

/// Stops at the first that Anki does not take.
Future<({int sent, int updated})> sendToAnkiConnect(
  List<VocabularyWord> words,
  AnkiTargets target,
  AppLocalizations l10n, {
  AnkiMediaOf media = _none,
}) async {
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
        target(w),
        media: await media(w),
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

/// Kept for the returns that open the rest of a send.
AnkiMediaOf _media = _none;

Future<void> addToAnkiMobile(
  VocabularyWord w,
  AnkiTargets target,
  AppLocalizations l10n, {
  AnkiMediaOf media = _none,
}) async {
  if (ankiPreparing.value) return;
  _queue = null;
  _media = media;
  await _open(w, target, l10n, rest: false);
}

Future<void> sendToAnkiMobile(
  List<VocabularyWord> words,
  AnkiTargets target,
  AppLocalizations l10n, {
  AnkiMediaOf media = _none,
}) async {
  if (ankiPreparing.value) return;
  _media = media;
  _queue = [
    for (final w in words)
      if (!_unanswered.contains(w.id)) w.id!,
    for (final w in words)
      if (_unanswered.contains(w.id)) w.id!,
  ];
  _arrived = 0;
  await _next(target, l10n);
}

Future<void> _next(AnkiTargets target, AppLocalizations l10n) async {
  final queue = _queue;
  while (queue != null && queue.isNotEmpty) {
    final word = vocabularyRepository.byId(queue.removeAt(0));
    if (word != null) return _open(word, target, l10n, rest: true);
  }
  _queue = null;
  if (_arrived > 0) botToast(l10n.anki_sent(_arrived), second: 3);
}

Future<void> _open(
  VocabularyWord w,
  AnkiTargets target,
  AppLocalizations l10n, {
  required bool rest,
}) async {
  _unanswered.add(w.id!);
  ankiPreparing.value = true;
  final bool opened;
  try {
    opened = await launchUrl(
      ankiMobileLink(w, target(w), media: await _media(w), rest: rest),
      mode: LaunchMode.externalApplication,
    ).catchError((Object _) => false);
  } finally {
    ankiPreparing.value = false;
  }
  if (opened) return;
  _queue = null;
  _unanswered.remove(w.id);
  botToast(l10n.anki_mobile_missing, second: 4);
}

/// AnkiMobile came back through [link] with a card added.
Future<void> ankiMobileReturned(
  Uri link,
  AnkiTargets target,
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
  await _next(target, l10n);
}
